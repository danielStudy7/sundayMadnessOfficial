// Edge Function: Importiert eine Sleeper-Liga in seasons / season_entries /
// matchups / trades. Manager-Mapping über sleeper_manager_map.
//
// Nur dokumentierte Sleeper-Endpoints (https://docs.sleeper.com/):
//   GET /league/{id}
//   GET /league/{id}/users
//   GET /league/{id}/rosters
//   GET /league/{id}/matchups/{week}
//   GET /league/{id}/winners_bracket
//   GET /league/{id}/losers_bracket
//   GET /league/{id}/transactions/{round}
//   GET /user/{user_id}/leagues/nfl/{season}
//   GET /state/nfl
//   GET /players/nfl
// Avatare: https://sleepercdn.com/avatars/{avatar_id}
//
// Nicht angebunden (keine App-Oberfläche): Drafts, traded_picks,
// Trending Players.
//
// Body:
//   { league_id, action: "list_seasons" }
//     → { seasons: [{ year, sleeper_league_id, status }] }
//   { league_id, years?: number[], import_history?: boolean }
//     → import selected / all seasons
//
// Sleeper hat keinen eigenen „Jahre“-Endpoint: verfügbare Saisons kommen
// aus GET /league/{id} (Feld season), Walk über previous_league_id und
// GET /user/{id}/leagues/nfl/{season} für dieselbe Liga-Kette.
//
// Deploy: supabase functions deploy import_sleeper

import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";
import { corsHeadersFor } from "../_shared/cors.ts";
import {
  decideMatchupWrite,
  indexExistingMatchups,
  pointsForExistingSides,
  shouldSkipCompleteSeasonOverwrite,
  shouldSkipExistingTrade,
  unorderedPairKey,
  type ExistingMatchup,
} from "./incremental_sync.ts";
import {
  asSleeperId,
  collectKnownIds,
  leagueBelongsToChain,
  MAX_HISTORY_SEASONS,
  mergeSeasonRefs,
  pickDiscoveryUserIds,
  seasonRefFromLeague,
  SLEEPER_ID_RE,
  yearsToScan,
  type SleeperSeasonRef,
} from "./season_discovery.ts";

const SLEEPER_BASE = "https://api.sleeper.app/v1";
const SLEEPER_AVATAR_BASE = "https://sleepercdn.com/avatars";
const SLEEPER_CONCURRENCY = 5;

Deno.serve(async (req) => {
  const corsHeaders = corsHeadersFor(req);

  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const response = await handleRequest(req);
  for (const [name, value] of Object.entries(corsHeaders)) {
    response.headers.set(name, value);
  }
  return response;
});

async function handleRequest(req: Request): Promise<Response> {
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
      action?: string;
      years?: unknown;
      import_history?: boolean;
    } | null;

    const leagueId = body?.league_id?.trim();
    if (!leagueId) {
      return jsonResponse({ error: "league_id is required" }, 400);
    }

    const action = body?.action?.trim() || "import";
    let requestedYears: number[] | null = null;
    try {
      requestedYears = parseYears(body?.years);
    } catch (parseError) {
      const message = parseError instanceof Error
        ? parseError.message
        : String(parseError);
      return jsonResponse({ error: message }, 400);
    }
    const importHistory = body?.import_history !== false;

    const { data: league, error: leagueError } = await admin
      .from("leagues")
      .select(
        "id, platform, external_id, pickem_pick_deadline_dow, " +
          "pickem_pick_deadline_time, pickem_close_dow, pickem_close_time",
      )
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

    const available = await collectSleeperSeasons(
      requireSleeperId(league.external_id, "external_id"),
    );

    if (action === "list_seasons") {
      return jsonResponse({
        seasons: available.map((s) => ({
          year: s.year,
          sleeper_league_id: s.sleeperLeagueId,
          status: s.status,
        })),
      }, 200);
    }

    if (action !== "import") {
      return jsonResponse({ error: `Unknown action: ${action}` }, 400);
    }

    if (requestedYears != null && requestedYears.length === 0) {
      return jsonResponse({ error: "years must not be empty" }, 400);
    }

    const toImport = selectSeasons(available, requestedYears, importHistory);
    if (toImport.length === 0) {
      return jsonResponse(
        { error: "No matching Sleeper seasons for the selected years" },
        400,
      );
    }

    const nflState = await fetchNflState();
    const players = createPlayerCatalog();
    const pickem = pickemSettingsFromLeague(league);

    let seasonCount = 0;
    let matchupCount = 0;
    let managerCount = 0;
    let tradeCount = 0;
    const years: number[] = [];

    for (const season of toImport) {
      const result = await importOneSleeperSeason(
        admin,
        leagueId,
        season.sleeperLeagueId,
        { nflState, players, pickem },
      );
      seasonCount += 1;
      matchupCount += result.matchupCount;
      tradeCount += result.tradeCount;
      managerCount = Math.max(managerCount, result.managerCount);
      years.push(result.year);
    }

    return jsonResponse({
      success: true,
      season_count: seasonCount,
      matchup_count: matchupCount,
      manager_count: managerCount,
      trade_count: tradeCount,
      years,
    }, 200);
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    return jsonResponse({ error: message }, 500);
  }
}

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

interface ImportContext {
  nflState: NflState | null;
  players: PlayerCatalog;
  pickem: PickemSettings;
}

interface PickemSettings {
  pickDeadlineDow: number;
  pickDeadlineTime: string;
  closeDow: number;
  closeTime: string;
}

/**
 * Saisons der verknüpften Sleeper-Liga:
 * 1) previous_league_id rückwärts
 * 2) User-Ligen je Saison bis zur aktuellen NFL-Saison (vorwärts + Lücken)
 */
async function collectSleeperSeasons(
  startId: string,
): Promise<SleeperSeasonRef[]> {
  const found: SleeperSeasonRef[] = [];
  let current: string | null = startId;
  const visited = new Set<string>();

  while (current && found.length < MAX_HISTORY_SEASONS) {
    if (visited.has(current)) break;
    visited.add(current);

    const league = await sleeperFetch<SleeperLeague>(`/league/${current}`);
    const ref = seasonRefFromLeague(current, league);
    if (ref) found.push(ref);
    current = asSleeperId(league.previous_league_id);
  }

  let merged = mergeSeasonRefs(found);
  const leagueName = merged[0]?.name ?? found[0]?.name ?? null;
  const nflState = await fetchNflState();
  const currentNflYear = nflState?.season
    ? Number.parseInt(String(nflState.season), 10)
    : null;
  let users: SleeperUser[] = [];
  try {
    users = await sleeperFetch<SleeperUser[]>(`/league/${startId}/users`);
  } catch {
    users = [];
  }
  const userIds = pickDiscoveryUserIds(users);
  const nflYear = Number.isFinite(currentNflYear) ? currentNflYear : null;

  let grew = true;
  let guard = 0;
  while (grew && guard < MAX_HISTORY_SEASONS) {
    grew = false;
    guard += 1;
    const scanYears = yearsToScan({
      knownYears: merged.map((s) => s.year),
      currentNflYear: nflYear,
    }).slice().reverse();

    for (const year of scanYears) {
      for (const userId of userIds) {
        let leagues: SleeperLeague[] = [];
        try {
          leagues = await sleeperFetch<SleeperLeague[]>(
            `/user/${userId}/leagues/nfl/${year}`,
          );
        } catch {
          continue;
        }
        if (!Array.isArray(leagues)) continue;
        for (const league of leagues) {
          const leagueId = asSleeperId(league.league_id);
          if (!leagueId) continue;
          const ref = seasonRefFromLeague(leagueId, league);
          if (!ref) continue;
          const known = collectKnownIds(merged);
          if (
            leagueBelongsToChain({
              candidate: ref,
              knownIds: known.ids,
              knownPreviousIds: known.previousIds,
              leagueName,
            })
          ) {
            const before = merged.length;
            merged = mergeSeasonRefs([...merged, ref]);
            if (merged.length > before) grew = true;
          }
        }
      }
    }
  }

  return merged.slice(0, MAX_HISTORY_SEASONS);
}

function selectSeasons(
  available: SleeperSeasonRef[],
  requestedYears: number[] | null,
  importHistory: boolean,
): SleeperSeasonRef[] {
  if (requestedYears != null) {
    const wanted = new Set(requestedYears);
    return available.filter((s) => wanted.has(s.year));
  }
  if (!importHistory) {
    return available.slice(0, 1);
  }
  return available;
}

function parseYears(value: unknown): number[] | null {
  if (value == null) return null;
  if (!Array.isArray(value)) {
    throw new Error("years must be an array of numbers");
  }
  const years: number[] = [];
  for (const item of value) {
    const year = typeof item === "number"
      ? item
      : Number.parseInt(String(item), 10);
    if (!Number.isFinite(year) || year < 2000 || year > 2100) {
      throw new Error(`Invalid year: ${String(item)}`);
    }
    years.push(Math.trunc(year));
  }
  return [...new Set(years)];
}

async function importOneSleeperSeason(
  admin: SupabaseClient,
  appLeagueId: string,
  sleeperLeagueId: string,
  ctx: ImportContext,
): Promise<{
  year: number;
  matchupCount: number;
  managerCount: number;
  tradeCount: number;
}> {
  requireSleeperId(sleeperLeagueId, "league_id");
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
  const lastScored = Number(league.settings?.last_scored_leg ?? 0);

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

  const { data: existingSeason } = await admin
    .from("seasons")
    .select("id, is_complete")
    .eq("league_id", appLeagueId)
    .eq("year", year)
    .maybeSingle();

  const seasonCompleteLocally = shouldSkipCompleteSeasonOverwrite(
    existingSeason
      ? { isComplete: existingSeason.is_complete === true }
      : null,
  );

  let seasonId: string;
  if (existingSeason?.id && seasonCompleteLocally) {
    seasonId = existingSeason.id as string;
  } else {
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
    seasonId = seasonRow.id as string;
  }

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
        numTeams,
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
    if (seasonCompleteLocally) {
      const { data: existingEntries } = await admin
        .from("season_entries")
        .select("manager_id")
        .eq("season_id", seasonId);
      const have = new Set(
        (existingEntries ?? []).map((row) => row.manager_id as string),
      );
      const missing = entryRows.filter((row) => !have.has(row.manager_id));
      if (missing.length > 0) {
        const { error: entryError } = await admin
          .from("season_entries")
          .insert(missing);
        if (entryError) {
          throw new Error(entryError.message);
        }
      }
    } else {
      const { error: entryError } = await admin
        .from("season_entries")
        .upsert(entryRows, { onConflict: "season_id,manager_id" });
      if (entryError) {
        throw new Error(entryError.message);
      }
    }
  }

  const lastWeek = resolveLastWeek(
    league,
    playoffWeekStart,
    ctx.nflState,
  );
  const consolationPairs = consolationRosterPairs(losersBracket);
  const weekPayloads = await fetchWeekPayloads(sleeperLeagueId, lastWeek);

  // Wochen-Defaults vor den Matchups setzen, damit der Insert-Trigger
  // die NFL-Kalenderfristen nicht mit "nächster Wochentag ab jetzt" überschreibt.
  await seedSeasonWeeks(
    admin,
    seasonId,
    year,
    lastWeek,
    ctx.nflState,
    ctx.pickem,
  );

  let matchupCount = 0;
  let tradeCount = 0;

  const { data: existingMatchupRows, error: existingMatchupError } = await admin
    .from("matchups")
    .select("id, week, home_manager_id, away_manager_id, is_final")
    .eq("season_id", seasonId);
  if (existingMatchupError) {
    throw new Error(existingMatchupError.message);
  }
  const existingMatchups = indexExistingMatchups(
    (existingMatchupRows ?? []).map((row) => ({
      id: row.id as string,
      week: row.week as number,
      homeManagerId: row.home_manager_id as string,
      awayManagerId: row.away_manager_id as string,
      isFinal: row.is_final === true,
    } satisfies ExistingMatchup)),
  );

  for (const payload of weekPayloads) {
    const pairs = pairMatchups(payload.matchups);
    const inserts = [];

    for (const [a, b] of pairs) {
      const homeManagerId = rosterToManager.get(a.roster_id);
      const awayManagerId = rosterToManager.get(b.roster_id);
      if (!homeManagerId || !awayManagerId) continue;

      const homePts = matchupPoints(a);
      const awayPts = matchupPoints(b);
      const hasScores = homePts != null && awayPts != null;
      const isFinal = hasScores &&
        weekIsScored(payload.week, lastScored, isComplete);

      // Deterministic home/away so re-sync hits the same unique key.
      const [homeId, awayId, hp, ap] = homeManagerId < awayManagerId
        ? [homeManagerId, awayManagerId, homePts ?? 0, awayPts ?? 0]
        : [awayManagerId, homeManagerId, awayPts ?? 0, homePts ?? 0];

      const isPlayoff = payload.week >= playoffWeekStart;
      const isConsolation = isPlayoff &&
        consolationPairs.has(pairKey(a.roster_id, b.roster_id));

      const incoming = {
        week: payload.week,
        homeManagerId: homeId,
        awayManagerId: awayId,
        homePoints: hp,
        awayPoints: ap,
        isFinal,
        isPlayoff,
        isConsolation,
      };
      const existing = existingMatchups.get(
        unorderedPairKey(payload.week, homeId, awayId),
      );
      const decision = decideMatchupWrite({
        incoming,
        existing,
        seasonCompleteLocally,
      });

      if (decision.type === "insert") {
        inserts.push({
          season_id: seasonId,
          week: payload.week,
          is_playoff: isPlayoff,
          is_consolation: isConsolation,
          is_final: isFinal,
          home_manager_id: homeId,
          away_manager_id: awayId,
          home_points: hp,
          away_points: ap,
        });
        matchupCount += 1;
      } else if (decision.type === "update_open" && existing) {
        const mapped = pointsForExistingSides(existing, incoming);
        const { error: updateError } = await admin
          .from("matchups")
          .update({
            is_playoff: isPlayoff,
            is_consolation: isConsolation,
            is_final: isFinal,
            home_points: mapped.homePoints,
            away_points: mapped.awayPoints,
          })
          .eq("id", decision.existingId);
        if (updateError) {
          throw new Error(updateError.message);
        }
        matchupCount += 1;
      }
    }

    if (inserts.length > 0) {
      const { error: matchupError } = await admin
        .from("matchups")
        .insert(inserts);
      if (matchupError) {
        throw new Error(matchupError.message);
      }
    }

    tradeCount += await importWeekTrades(
      admin,
      seasonId,
      payload.week,
      payload.transactions,
      rosterToManager,
      ctx.players,
    );
  }

  const { error: awardError } = await admin.rpc("award_auto_achievements", {
    p_season_id: seasonId,
  });
  if (awardError) {
    // Migration kann lokal noch fehlen; Sync selbst bleibt gültig.
    console.error("award_auto_achievements failed", awardError.message);
  }

  return {
    year,
    matchupCount,
    managerCount: rosterToManager.size,
    tradeCount,
  };
}

async function fetchWeekPayloads(
  sleeperLeagueId: string,
  lastWeek: number,
): Promise<WeekPayload[]> {
  const weeks = Array.from({ length: lastWeek }, (_, i) => i + 1);
  return mapPool(weeks, SLEEPER_CONCURRENCY, async (week) => {
    const [matchups, transactions] = await Promise.all([
      sleeperFetch<SleeperMatchup[]>(
        `/league/${sleeperLeagueId}/matchups/${week}`,
      ),
      sleeperFetch<SleeperTransaction[]>(
        `/league/${sleeperLeagueId}/transactions/${week}`,
      ).catch(() => [] as SleeperTransaction[]),
    ]);
    return {
      week,
      matchups: Array.isArray(matchups) ? matchups : [],
      transactions: Array.isArray(transactions) ? transactions : [],
    };
  });
}

async function importWeekTrades(
  admin: SupabaseClient,
  seasonId: string,
  week: number,
  transactions: SleeperTransaction[],
  rosterToManager: Map<number, string>,
  players: PlayerCatalog,
): Promise<number> {
  const trades = transactions.filter((tx) =>
    tx.type === "trade" && tx.status === "complete" && tx.transaction_id
  );
  if (trades.length === 0) return 0;

  let imported = 0;
  for (const tx of trades) {
    const didImport = await importOneTrade(
      admin,
      seasonId,
      week,
      tx,
      rosterToManager,
      players,
    );
    if (didImport) imported += 1;
  }
  return imported;
}

async function importOneTrade(
  admin: SupabaseClient,
  seasonId: string,
  week: number,
  tx: SleeperTransaction,
  rosterToManager: Map<number, string>,
  players: PlayerCatalog,
): Promise<boolean> {
  const rosterIds = (tx.roster_ids ?? []).filter((id) =>
    typeof id === "number"
  );
  const adds = tx.adds ?? {};
  const drops = tx.drops ?? {};
  const items: Array<{
    fromManagerId: string;
    toManagerId: string;
    sleeperPlayerId: string;
    name: string;
    position: string | null;
    nflTeam: string | null;
  }> = [];

  for (const [playerId, toRosterRaw] of Object.entries(adds)) {
    const toRosterId = Number(toRosterRaw);
    const toManagerId = rosterToManager.get(toRosterId);
    if (!toManagerId) continue;

    const fromRosterId = senderRosterForAdd(
      playerId,
      toRosterId,
      drops,
      rosterIds,
    );
    const fromManagerId = fromRosterId != null
      ? rosterToManager.get(fromRosterId)
      : undefined;
    if (!fromManagerId || fromManagerId === toManagerId) continue;

    const info = await players.lookup(playerId);
    items.push({
      fromManagerId,
      toManagerId,
      sleeperPlayerId: playerId,
      name: info.name,
      position: info.position,
      nflTeam: info.team,
    });
  }

  for (const pick of tx.draft_picks ?? []) {
    const fromRoster = Number(pick.previous_owner_id ?? pick.roster_id);
    const toRoster = Number(pick.owner_id);
    const fromManagerId = rosterToManager.get(fromRoster);
    const toManagerId = rosterToManager.get(toRoster);
    if (!fromManagerId || !toManagerId || fromManagerId === toManagerId) {
      continue;
    }
    const seasonLabel = String(pick.season ?? "");
    const round = Number(pick.round ?? 0);
    const original = Number(pick.roster_id ?? fromRoster);
    items.push({
      fromManagerId,
      toManagerId,
      sleeperPlayerId: `pick:${seasonLabel}:R${round}:${original}`,
      name: `Draftpick ${seasonLabel} Runde ${round}`.trim(),
      position: "PICK",
      nflTeam: null,
    });
  }

  const note = tradeNote(tx);
  if (items.length === 0 && !note) return false;

  const { data: existingTrade } = await admin
    .from("trades")
    .select("id")
    .eq("sleeper_transaction_id", tx.transaction_id)
    .maybeSingle();
  if (shouldSkipExistingTrade(existingTrade?.id as string | undefined)) {
    return false;
  }

  const executedAt = tx.created
    ? new Date(tx.created).toISOString().slice(0, 10)
    : null;

  const { data: tradeRow, error: tradeError } = await admin
    .from("trades")
    .insert(
      {
        season_id: seasonId,
        week: tx.leg ?? week,
        executed_at: executedAt,
        note,
        sleeper_transaction_id: tx.transaction_id,
      },
    )
    .select("id")
    .single();

  if (tradeError || !tradeRow) {
    throw new Error(tradeError?.message ?? "Failed to insert trade");
  }
  const tradeId = tradeRow.id as string;

  if (items.length === 0) return true;

  const playerIds = await upsertSleeperPlayers(admin, items);
  const itemRows = items
    .map((item) => {
      const playerId = playerIds.get(item.sleeperPlayerId);
      if (!playerId) return null;
      return {
        trade_id: tradeId,
        from_manager_id: item.fromManagerId,
        to_manager_id: item.toManagerId,
        player_id: playerId,
      };
    })
    .filter((row): row is NonNullable<typeof row> => row != null);

  if (itemRows.length > 0) {
    const { error: itemError } = await admin.from("trade_items").insert(
      itemRows,
    );
    if (itemError) {
      throw new Error(itemError.message);
    }
  }

  return true;
}

function senderRosterForAdd(
  playerId: string,
  toRosterId: number,
  drops: Record<string, number>,
  rosterIds: number[],
): number | null {
  const droppedBy = drops[playerId];
  if (typeof droppedBy === "number" && droppedBy !== toRosterId) {
    return droppedBy;
  }
  const others = rosterIds.filter((id) => id !== toRosterId);
  return others.length === 1 ? others[0] : null;
}

function tradeNote(tx: SleeperTransaction): string | null {
  const parts: string[] = [];
  for (const move of tx.waiver_budget ?? []) {
    if (move.amount == null) continue;
    parts.push(
      `FAAB ${move.amount}: Roster ${move.sender} → Roster ${move.receiver}`,
    );
  }
  return parts.length > 0 ? parts.join("; ") : null;
}

async function upsertSleeperPlayers(
  admin: SupabaseClient,
  items: Array<{
    sleeperPlayerId: string;
    name: string;
    position: string | null;
    nflTeam: string | null;
  }>,
): Promise<Map<string, string>> {
  const unique = new Map<string, (typeof items)[number]>();
  for (const item of items) {
    if (!unique.has(item.sleeperPlayerId)) {
      unique.set(item.sleeperPlayerId, item);
    }
  }

  const result = new Map<string, string>();
  const rows = [...unique.values()].map((item) => ({
    sleeper_id: item.sleeperPlayerId,
    name: item.name.slice(0, 120),
    position: item.position,
    nfl_team: item.nflTeam,
  }));

  if (rows.length === 0) return result;

  const { data, error } = await admin
    .from("nfl_players")
    .upsert(rows, { onConflict: "sleeper_id" })
    .select("id, sleeper_id");

  if (error) {
    throw new Error(error.message);
  }
  for (const row of data ?? []) {
    const sleeperId = row.sleeper_id as string | null;
    if (sleeperId) result.set(sleeperId, row.id as string);
  }
  return result;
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
    const avatar = sleeperAvatarUrl(user?.avatar);

    let managerId = mapBySleeper.get(ownerId);

    if (!managerId) {
      const { data: byName } = await admin
        .from("managers")
        .select("id, avatar_url")
        .eq("display_name", displayName)
        .maybeSingle();

      if (byName?.id) {
        managerId = byName.id as string;
        await maybeSetAvatar(admin, managerId, byName.avatar_url, avatar);
      } else {
        const { data: inserted, error: insertError } = await admin
          .from("managers")
          .insert({
            display_name: displayName,
            is_active: true,
            avatar_url: avatar,
          })
          .select("id")
          .single();
        if (insertError || !inserted) {
          const { data: retry } = await admin
            .from("managers")
            .select("id, avatar_url")
            .eq("display_name", displayName)
            .single();
          if (!retry) {
            throw new Error(
              insertError?.message ??
                `Failed to create manager "${displayName}"`,
            );
          }
          managerId = retry.id as string;
          await maybeSetAvatar(admin, managerId, retry.avatar_url, avatar);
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
    } else if (avatar) {
      const { data: existing } = await admin
        .from("managers")
        .select("avatar_url")
        .eq("id", managerId)
        .maybeSingle();
      await maybeSetAvatar(admin, managerId, existing?.avatar_url, avatar);
    }

    result.set(roster.roster_id, managerId);
  }

  return result;
}

async function maybeSetAvatar(
  admin: SupabaseClient,
  managerId: string,
  current: unknown,
  next: string | null,
): Promise<void> {
  if (!next) return;
  const currentUrl = typeof current === "string" ? current.trim() : "";
  if (currentUrl.length > 0) return;
  const { error } = await admin
    .from("managers")
    .update({ avatar_url: next })
    .eq("id", managerId);
  if (error) {
    throw new Error(error.message);
  }
}

function sleeperAvatarUrl(avatar?: string | null): string | null {
  const id = avatar?.trim();
  if (!id || !SLEEPER_ID_RE.test(id)) return null;
  return `${SLEEPER_AVATAR_BASE}/${id}`;
}

function requireSleeperId(value: unknown, label: string): string {
  const id = asSleeperId(value);
  if (!id) {
    throw new Error(`Invalid Sleeper ${label}`);
  }
  return id;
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
  numTeams: number,
): number | null {
  for (const match of winners) {
    if (match.p == null) continue;
    if (match.w === rosterId) return match.p;
    if (match.l === rosterId && match.p === 1) return 2;
    if (match.l === rosterId && typeof match.p === "number") {
      return match.p + 1;
    }
  }
  const toilet = losers.find((m) => m.p === 1);
  if (toilet) {
    if (toilet.w === rosterId) return numTeams;
    if (toilet.l === rosterId) return Math.max(1, numTeams - 1);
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

function weekIsScored(
  week: number,
  lastScored: number,
  isComplete: boolean,
): boolean {
  if (isComplete) return true;
  if (lastScored > 0) return week <= lastScored;
  return false;
}

function resolveLastWeek(
  league: SleeperLeague,
  playoffWeekStart: number,
  nflState: NflState | null,
): number {
  const lastScored = Number(league.settings?.last_scored_leg ?? 0);
  if (league.status === "complete") {
    return Math.max(playoffWeekStart + 2, lastScored, 17);
  }
  if (lastScored > 0) {
    const liveWeek = nflState?.week && nflState.week > 0 ? nflState.week : 0;
    return Math.max(lastScored, liveWeek);
  }
  if (nflState?.week && nflState.week > 0) return nflState.week;
  return Math.max(playoffWeekStart - 1, 1);
}

async function fetchNflState(): Promise<NflState | null> {
  try {
    return await sleeperFetch<NflState>("/state/nfl");
  } catch {
    return null;
  }
}

async function seedSeasonWeeks(
  admin: SupabaseClient,
  seasonId: string,
  year: number,
  lastWeek: number,
  nflState: NflState | null,
  pickem: PickemSettings,
): Promise<void> {
  if (!nflState?.season || Number.parseInt(nflState.season, 10) !== year) {
    return;
  }
  if (!nflState.season_start_date) return;

  const { data: existing } = await admin
    .from("season_weeks")
    .select("week")
    .eq("season_id", seasonId);
  const have = new Set((existing ?? []).map((row) => row.week as number));

  const rows = [];
  for (let week = 1; week <= lastWeek; week++) {
    if (have.has(week)) continue;
    rows.push({
      season_id: seasonId,
      week,
      pick_deadline_at: weekTimestamp(
        nflState.season_start_date,
        week,
        pickem.pickDeadlineDow,
        pickem.pickDeadlineTime,
      ),
      closes_at: weekTimestamp(
        nflState.season_start_date,
        week,
        pickem.closeDow,
        pickem.closeTime,
      ),
    });
  }

  if (rows.length === 0) return;
  const { error } = await admin.from("season_weeks").insert(rows);
  if (error) {
    throw new Error(error.message);
  }
}

function pickemSettingsFromLeague(league: {
  pickem_pick_deadline_dow?: unknown;
  pickem_pick_deadline_time?: unknown;
  pickem_close_dow?: unknown;
  pickem_close_time?: unknown;
}): PickemSettings {
  return {
    pickDeadlineDow: Number(league.pickem_pick_deadline_dow ?? 4),
    pickDeadlineTime: String(league.pickem_pick_deadline_time ?? "23:59:00"),
    closeDow: Number(league.pickem_close_dow ?? 2),
    closeTime: String(league.pickem_close_time ?? "09:00:00"),
  };
}

/** ISO-Wochentag 1=Mo … 7=So, ausgehend von season_start_date (Woche 1). */
function weekTimestamp(
  seasonStartDate: string,
  week: number,
  isoDow: number,
  time: string,
): string {
  const start = new Date(`${seasonStartDate}T12:00:00Z`);
  if (Number.isNaN(start.getTime())) {
    throw new Error(`Invalid season_start_date: ${seasonStartDate}`);
  }
  const weekDate = new Date(start.getTime() + (week - 1) * 7 * 86_400_000);
  const utcDow = weekDate.getUTCDay() === 0 ? 7 : weekDate.getUTCDay();
  weekDate.setUTCDate(weekDate.getUTCDate() + (isoDow - utcDow));
  const [hours, minutes] = time.split(":");
  weekDate.setUTCHours(
    Number.parseInt(hours ?? "0", 10) || 0,
    Number.parseInt(minutes ?? "0", 10) || 0,
    0,
    0,
  );
  return weekDate.toISOString();
}

function createPlayerCatalog(): PlayerCatalog {
  let cache: Record<string, SleeperPlayer> | null = null;
  let loading: Promise<Record<string, SleeperPlayer>> | null = null;

  return {
    async lookup(playerId: string) {
      if (!cache) {
        loading ??= sleeperFetch<Record<string, SleeperPlayer>>("/players/nfl")
          .catch(() => ({}));
        cache = await loading;
      }
      const player = cache[playerId];
      if (!player) {
        return { name: playerId, position: null, team: null };
      }
      const name = [player.first_name, player.last_name]
        .filter((part) => !!part && part.trim().length > 0)
        .join(" ")
        .trim();
      return {
        name: name || playerId,
        position: player.position ?? player.fantasy_positions?.[0] ?? null,
        team: player.team ?? null,
      };
    },
  };
}

async function mapPool<T, R>(
  items: T[],
  concurrency: number,
  fn: (item: T) => Promise<R>,
): Promise<R[]> {
  const results: R[] = new Array(items.length);
  let next = 0;
  const workerCount = Math.max(1, Math.min(concurrency, items.length));

  async function worker() {
    while (next < items.length) {
      const index = next++;
      results[index] = await fn(items[index]);
    }
  }

  await Promise.all(Array.from({ length: workerCount }, () => worker()));
  return results;
}

async function sleeperFetch<T>(path: string): Promise<T> {
  let lastError: Error | null = null;
  for (let attempt = 0; attempt < 4; attempt++) {
    const res = await fetch(`${SLEEPER_BASE}${path}`, {
      headers: { Accept: "application/json" },
    });
    if (res.status === 429) {
      lastError = new Error(`Sleeper API ${path} failed: 429`);
      await sleep(500 * (attempt + 1));
      continue;
    }
    if (!res.ok) {
      throw new Error(`Sleeper API ${path} failed: ${res.status}`);
    }
    return await res.json() as T;
  }
  throw lastError ?? new Error(`Sleeper API ${path} failed`);
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

// CORS-Header setzt der Deno.serve-Wrapper auf die fertige Response.
function jsonResponse(body: Record<string, unknown>, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

// ---------- Sleeper types (documented fields only) ----------

interface SleeperLeague {
  league_id?: string;
  name?: string;
  season: string;
  status?: string;
  total_rosters?: number;
  previous_league_id?: string | number | null;
  settings?: {
    playoff_week_start?: number;
    last_scored_leg?: number;
  };
}

interface SleeperUser {
  user_id: string;
  username?: string;
  display_name?: string;
  avatar?: string | null;
  is_owner?: boolean;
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

interface SleeperTransaction {
  type?: string;
  transaction_id?: string;
  status?: string;
  roster_ids?: number[];
  adds?: Record<string, number> | null;
  drops?: Record<string, number> | null;
  draft_picks?: SleeperDraftPick[];
  waiver_budget?: SleeperWaiverBudget[];
  creator?: string;
  created?: number;
  leg?: number;
}

interface SleeperDraftPick {
  season?: string;
  round?: number;
  roster_id?: number;
  previous_owner_id?: number;
  owner_id?: number;
}

interface SleeperWaiverBudget {
  sender?: number;
  receiver?: number;
  amount?: number;
}

interface SleeperPlayer {
  player_id?: string;
  first_name?: string;
  last_name?: string;
  position?: string;
  team?: string;
  fantasy_positions?: string[];
}

interface NflState {
  week?: number;
  season_type?: string;
  season_start_date?: string;
  season?: string;
  display_week?: number;
  leg?: number;
}

interface WeekPayload {
  week: number;
  matchups: SleeperMatchup[];
  transactions: SleeperTransaction[];
}

interface PlayerCatalog {
  lookup(
    playerId: string,
  ): Promise<{ name: string; position: string | null; team: string | null }>;
}
