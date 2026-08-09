// Edge Function: Importiert eine Sleeper-Liga (Rosters, Matchups, Users)
// in seasons / season_entries / matchups. Manager-Mapping über
// sleeper_manager_map, Fallback display_name.
//
// Body: { league_id: string, import_history?: boolean }
// Deploy: supabase functions deploy import_sleeper

import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

const SLEEPER_BASE = "https://api.sleeper.app/v1";
const MAX_HISTORY_SEASONS = 15;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    if (req.method !== "POST") {
      return jsonResponse({ error: "Method not allowed" }, 405);
    }

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const admin = createClient(supabaseUrl, serviceRoleKey);

    const jwt = authHeader.replace("Bearer ", "");
    const {
      data: { user },
      error: userError,
    } = await admin.auth.getUser(jwt);

    if (userError || !user) {
      return jsonResponse({ error: "Invalid or expired session" }, 401);
    }

    const body = await req.json().catch(() => null) as {
      league_id?: string;
      import_history?: boolean;
    } | null;

    const leagueId = body?.league_id?.trim();
    if (!leagueId) {
      return jsonResponse({ error: "league_id is required" }, 400);
    }

    const importHistory = body?.import_history !== false;

    const { data: league, error: leagueError } = await admin
      .from("leagues")
      .select("id, platform, external_id")
      .eq("id", leagueId)
      .maybeSingle();

    if (leagueError) {
      return jsonResponse({ error: leagueError.message }, 500);
    }
    if (!league) {
      return jsonResponse({ error: "League not found" }, 404);
    }
    if (!league.external_id) {
      return jsonResponse(
        { error: "League has no external_id (Sleeper league_id)" },
        400,
      );
    }

    const isAdmin = await callerIsLeagueAdmin(admin, user.id, leagueId);
    if (!isAdmin) {
      return jsonResponse({ error: "Only owner/admin may sync Sleeper" }, 403);
    }

    const sleeperIds = await collectSleeperLeagueIds(
      String(league.external_id),
      importHistory,
    );

    let seasonCount = 0;
    let matchupCount = 0;
    let managerCount = 0;
    const years: number[] = [];

    for (const sleeperLeagueId of sleeperIds) {
      const result = await importOneSleeperSeason(
        admin,
        leagueId,
        sleeperLeagueId,
      );
      seasonCount += 1;
      matchupCount += result.matchupCount;
      managerCount = Math.max(managerCount, result.managerCount);
      years.push(result.year);
    }

    return jsonResponse({
      success: true,
      season_count: seasonCount,
      matchup_count: matchupCount,
      manager_count: managerCount,
      years,
    }, 200);
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    return jsonResponse({ error: message }, 500);
  }
});

async function callerIsLeagueAdmin(
  admin: SupabaseClient,
  userId: string,
  leagueId: string,
): Promise<boolean> {
  const { data: managers } = await admin
    .from("managers")
    .select("id")
    .eq("user_id", userId);

  const managerIds = (managers ?? []).map((m) => m.id as string);
  if (managerIds.length === 0) return false;

  const { data: membership } = await admin
    .from("league_members")
    .select("role")
    .eq("league_id", leagueId)
    .in("manager_id", managerIds)
    .in("role", ["owner", "admin"])
    .limit(1)
    .maybeSingle();

  return membership != null;
}

/** Walk previous_league_id chain (newest first). */
async function collectSleeperLeagueIds(
  startId: string,
  importHistory: boolean,
): Promise<string[]> {
  const ids: string[] = [];
  let current: string | null = startId;

  while (current && ids.length < (importHistory ? MAX_HISTORY_SEASONS : 1)) {
    ids.push(current);
    if (!importHistory) break;

    const league = await sleeperFetch<SleeperLeague>(`/league/${current}`);
    current = league.previous_league_id || null;
  }

  return ids;
}

async function importOneSleeperSeason(
  admin: SupabaseClient,
  appLeagueId: string,
  sleeperLeagueId: string,
): Promise<{ year: number; matchupCount: number; managerCount: number }> {
  const [league, users, rosters] = await Promise.all([
    sleeperFetch<SleeperLeague>(`/league/${sleeperLeagueId}`),
    sleeperFetch<SleeperUser[]>(`/league/${sleeperLeagueId}/users`),
    sleeperFetch<SleeperRoster[]>(`/league/${sleeperLeagueId}/rosters`),
  ]);

  const year = Number.parseInt(String(league.season), 10);
  if (!Number.isFinite(year)) {
    throw new Error(`Invalid Sleeper season for league ${sleeperLeagueId}`);
  }

  const playoffWeekStart = Number(league.settings?.playoff_week_start ?? 15);
  const regularSeasonGames = Math.max(1, playoffWeekStart - 1);
  const numTeams = Math.max(1, league.total_rosters ?? rosters.length);
  const isComplete = league.status === "complete";

  const userById = new Map(users.map((u) => [u.user_id, u]));
  const rosterToManager = await resolveManagers(
    admin,
    appLeagueId,
    rosters,
    userById,
  );

  let winnersBracket: SleeperBracketMatch[] = [];
  let losersBracket: SleeperBracketMatch[] = [];
  try {
    winnersBracket = await sleeperFetch<SleeperBracketMatch[]>(
      `/league/${sleeperLeagueId}/winners_bracket`,
    );
  } catch {
    // Bracket may be missing mid-season.
  }
  try {
    losersBracket = await sleeperFetch<SleeperBracketMatch[]>(
      `/league/${sleeperLeagueId}/losers_bracket`,
    );
  } catch {
    // optional
  }

  const championRosterId = winnersBracket.find((m) => m.p === 1)?.w ?? null;
  const runnerUpRosterId = winnersBracket.find((m) => m.p === 1)?.l ?? null;
  const toiletRosterId = losersBracket.find((m) => m.p === 1)?.w ?? null;

  const championId = championRosterId != null
    ? rosterToManager.get(championRosterId) ?? null
    : null;
  const runnerUpId = runnerUpRosterId != null
    ? rosterToManager.get(runnerUpRosterId) ?? null
    : null;
  const toiletBowlId = toiletRosterId != null
    ? rosterToManager.get(toiletRosterId) ?? null
    : null;

  const playoffRosterIds = new Set<number>();
  for (const match of winnersBracket) {
    if (typeof match.t1 === "number") playoffRosterIds.add(match.t1);
    if (typeof match.t2 === "number") playoffRosterIds.add(match.t2);
  }

  const { data: seasonRow, error: seasonError } = await admin
    .from("seasons")
    .upsert(
      {
        league_id: appLeagueId,
        year,
        regular_season_games: regularSeasonGames,
        num_teams: numTeams,
        is_complete: isComplete,
        champion_id: championId,
        runner_up_id: runnerUpId,
        toilet_bowl_id: toiletBowlId,
      },
      { onConflict: "league_id,year" },
    )
    .select("id")
    .single();

  if (seasonError || !seasonRow) {
    throw new Error(seasonError?.message ?? "Failed to upsert season");
  }
  const seasonId = seasonRow.id as string;

  const standings = buildStandings(rosters);
  const entryRows = rosters
    .filter((r) => rosterToManager.has(r.roster_id))
    .map((roster) => {
      const settings = roster.settings ?? {};
      const pointsFor = sleeperPoints(settings.fpts, settings.fpts_decimal);
      const pointsAgainst = sleeperPoints(
        settings.fpts_against,
        settings.fpts_against_decimal,
      );
      const rank = standings.get(roster.roster_id) ?? null;
      const finalRank = finalRankForRoster(
        roster.roster_id,
        winnersBracket,
        losersBracket,
      );

      return {
        season_id: seasonId,
        manager_id: rosterToManager.get(roster.roster_id)!,
        points_for: pointsFor,
        points_against: pointsAgainst,
        wins: settings.wins ?? 0,
        losses: settings.losses ?? 0,
        ties: settings.ties ?? 0,
        regular_season_rank: rank,
        final_rank: finalRank,
        made_playoffs: playoffRosterIds.has(roster.roster_id),
      };
    });

  if (entryRows.length > 0) {
    const { error: entryError } = await admin
      .from("season_entries")
      .upsert(entryRows, { onConflict: "season_id,manager_id" });
    if (entryError) {
      throw new Error(entryError.message);
    }
  }

  const lastWeek = await resolveLastWeek(league, playoffWeekStart);
  const consolationPairs = consolationRosterPairs(losersBracket);
  let matchupCount = 0;

  for (let week = 1; week <= lastWeek; week++) {
    const weekMatchups = await sleeperFetch<SleeperMatchup[]>(
      `/league/${sleeperLeagueId}/matchups/${week}`,
    );
    const pairs = pairMatchups(weekMatchups);
    const rows = [];

    for (const [a, b] of pairs) {
      const homeManagerId = rosterToManager.get(a.roster_id);
      const awayManagerId = rosterToManager.get(b.roster_id);
      if (!homeManagerId || !awayManagerId) continue;

      const homePts = matchupPoints(a);
      const awayPts = matchupPoints(b);
      const hasScores = homePts != null && awayPts != null;

      // Deterministic home/away so re-sync hits the same unique key.
      const [homeId, awayId, hp, ap] = homeManagerId < awayManagerId
        ? [homeManagerId, awayManagerId, homePts ?? 0, awayPts ?? 0]
        : [awayManagerId, homeManagerId, awayPts ?? 0, homePts ?? 0];

      const isPlayoff = week >= playoffWeekStart;
      const isConsolation = isPlayoff &&
        consolationPairs.has(pairKey(a.roster_id, b.roster_id));

      rows.push({
        season_id: seasonId,
        week,
        is_playoff: isPlayoff,
        is_consolation: isConsolation,
        is_final: hasScores,
        home_manager_id: homeId,
        away_manager_id: awayId,
        home_points: hp,
        away_points: ap,
      });
    }

    if (rows.length > 0) {
      const { error: matchupError } = await admin
        .from("matchups")
        .upsert(rows, {
          onConflict: "season_id,week,home_manager_id,away_manager_id",
        });
      if (matchupError) {
        throw new Error(matchupError.message);
      }
      matchupCount += rows.length;
    }
  }

  return {
    year,
    matchupCount,
    managerCount: rosterToManager.size,
  };
}

async function resolveManagers(
  admin: SupabaseClient,
  leagueId: string,
  rosters: SleeperRoster[],
  userById: Map<string, SleeperUser>,
): Promise<Map<number, string>> {
  const result = new Map<number, string>();

  const { data: existingMap } = await admin
    .from("sleeper_manager_map")
    .select("sleeper_user_id, manager_id")
    .eq("league_id", leagueId);

  const mapBySleeper = new Map<string, string>(
    (existingMap ?? []).map((row) => [
      row.sleeper_user_id as string,
      row.manager_id as string,
    ]),
  );

  for (const roster of rosters) {
    const ownerId = roster.owner_id;
    if (!ownerId) continue;

    const user = userById.get(ownerId);
    const displayName = (user?.display_name?.trim() ||
      user?.username?.trim() ||
      `Sleeper ${ownerId.slice(-6)}`).slice(0, 80);

    let managerId = mapBySleeper.get(ownerId);

    if (!managerId) {
      const { data: byName } = await admin
        .from("managers")
        .select("id")
        .eq("display_name", displayName)
        .maybeSingle();

      if (byName?.id) {
        managerId = byName.id as string;
      } else {
        const { data: inserted, error: insertError } = await admin
          .from("managers")
          .insert({ display_name: displayName, is_active: true })
          .select("id")
          .single();
        if (insertError || !inserted) {
          // Race on unique display_name — re-select.
          const { data: retry } = await admin
            .from("managers")
            .select("id")
            .eq("display_name", displayName)
            .single();
          if (!retry) {
            throw new Error(
              insertError?.message ??
                `Failed to create manager "${displayName}"`,
            );
          }
          managerId = retry.id as string;
        } else {
          managerId = inserted.id as string;
        }
      }

      const { error: mapError } = await admin.from("sleeper_manager_map").upsert(
        {
          league_id: leagueId,
          sleeper_user_id: ownerId,
          manager_id: managerId,
        },
        { onConflict: "league_id,sleeper_user_id" },
      );
      if (mapError) {
        throw new Error(mapError.message);
      }
      mapBySleeper.set(ownerId, managerId);
    }

    result.set(roster.roster_id, managerId);
  }

  return result;
}

function buildStandings(rosters: SleeperRoster[]): Map<number, number> {
  const sorted = [...rosters].sort((a, b) => {
    const sa = a.settings ?? {};
    const sb = b.settings ?? {};
    const winsA = sa.wins ?? 0;
    const winsB = sb.wins ?? 0;
    if (winsB !== winsA) return winsB - winsA;
    const pfA = sleeperPoints(sa.fpts, sa.fpts_decimal);
    const pfB = sleeperPoints(sb.fpts, sb.fpts_decimal);
    return pfB - pfA;
  });

  const ranks = new Map<number, number>();
  sorted.forEach((roster, index) => {
    ranks.set(roster.roster_id, index + 1);
  });
  return ranks;
}

function finalRankForRoster(
  rosterId: number,
  winners: SleeperBracketMatch[],
  losers: SleeperBracketMatch[],
): number | null {
  for (const match of winners) {
    if (match.p == null) continue;
    if (match.w === rosterId) return match.p;
    if (match.l === rosterId && match.p === 1) return 2;
    if (match.l === rosterId && typeof match.p === "number") {
      return match.p + 1;
    }
  }
  for (const match of losers) {
    if (match.p == null) continue;
    if (match.w === rosterId) {
      // Toilet bowl "winner" is last place among consolation.
      // Leave null unless p marks a known placement.
      return null;
    }
  }
  return null;
}

function consolationRosterPairs(
  losers: SleeperBracketMatch[],
): Set<string> {
  const pairs = new Set<string>();
  for (const match of losers) {
    if (typeof match.t1 === "number" && typeof match.t2 === "number") {
      pairs.add(pairKey(match.t1, match.t2));
    }
  }
  return pairs;
}

function pairKey(a: number, b: number): string {
  return a < b ? `${a}:${b}` : `${b}:${a}`;
}

function pairMatchups(
  weekMatchups: SleeperMatchup[],
): Array<[SleeperMatchup, SleeperMatchup]> {
  const byId = new Map<number, SleeperMatchup[]>();
  for (const m of weekMatchups) {
    if (m.matchup_id == null) continue;
    const list = byId.get(m.matchup_id) ?? [];
    list.push(m);
    byId.set(m.matchup_id, list);
  }

  const pairs: Array<[SleeperMatchup, SleeperMatchup]> = [];
  for (const group of byId.values()) {
    if (group.length >= 2) {
      pairs.push([group[0], group[1]]);
    }
  }
  return pairs;
}

function matchupPoints(m: SleeperMatchup): number | null {
  if (m.custom_points != null && Number.isFinite(m.custom_points)) {
    return Number(m.custom_points);
  }
  if (m.points == null || !Number.isFinite(m.points)) return null;
  return Number(m.points);
}

function sleeperPoints(
  whole: number | undefined,
  decimal: number | undefined,
): number {
  return (whole ?? 0) + (decimal ?? 0) / 100;
}

async function resolveLastWeek(
  league: SleeperLeague,
  playoffWeekStart: number,
): Promise<number> {
  const lastScored = Number(league.settings?.last_scored_leg ?? 0);
  if (league.status === "complete") {
    return Math.max(playoffWeekStart + 2, lastScored, 17);
  }
  if (lastScored > 0) return lastScored;

  try {
    const state = await sleeperFetch<{ week?: number }>("/state/nfl");
    if (state.week && state.week > 0) return state.week;
  } catch {
    // fall through
  }
  return Math.max(playoffWeekStart - 1, 1);
}

async function sleeperFetch<T>(path: string): Promise<T> {
  const res = await fetch(`${SLEEPER_BASE}${path}`, {
    headers: { Accept: "application/json" },
  });
  if (!res.ok) {
    throw new Error(`Sleeper API ${path} failed: ${res.status}`);
  }
  return await res.json() as T;
}

function jsonResponse(body: Record<string, unknown>, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

// ---------- Sleeper types ----------

interface SleeperLeague {
  season: string;
  status?: string;
  total_rosters?: number;
  previous_league_id?: string | null;
  settings?: {
    playoff_week_start?: number;
    last_scored_leg?: number;
  };
}

interface SleeperUser {
  user_id: string;
  username?: string;
  display_name?: string;
}

interface SleeperRoster {
  roster_id: number;
  owner_id: string | null;
  settings?: {
    wins?: number;
    losses?: number;
    ties?: number;
    fpts?: number;
    fpts_decimal?: number;
    fpts_against?: number;
    fpts_against_decimal?: number;
  };
}

interface SleeperMatchup {
  roster_id: number;
  matchup_id: number | null;
  points?: number | null;
  custom_points?: number | null;
}

interface SleeperBracketMatch {
  r: number;
  m: number;
  t1?: number | null;
  t2?: number | null;
  w?: number | null;
  l?: number | null;
  p?: number | null;
}
