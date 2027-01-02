/** Reine Sleeper-Saison-Discovery ohne HTTP. */

export const SLEEPER_ID_RE = /^[A-Za-z0-9_-]{1,64}$/;
export const MAX_HISTORY_SEASONS = 15;
export const MIN_SLEEPER_SEASON = 2017;

export interface SleeperSeasonRef {
  year: number;
  sleeperLeagueId: string;
  status: string | null;
  name: string | null;
  previousLeagueId: string | null;
}

export interface SleeperLeagueLike {
  league_id?: string | number | null;
  season?: string | number | null;
  status?: string | null;
  name?: string | null;
  previous_league_id?: string | number | null;
}

export function asSleeperId(value: unknown): string | null {
  if (value == null) return null;
  const id = String(value).trim();
  if (!id || id === "0") return null;
  if (!SLEEPER_ID_RE.test(id)) return null;
  return id;
}

export function parseSeasonYear(value: unknown): number | null {
  const year = Number.parseInt(String(value ?? ""), 10);
  if (!Number.isFinite(year) || year < 2000 || year > 2100) return null;
  return year;
}

export function normalizeLeagueName(name: string | null | undefined): string {
  return (name ?? "").trim().toLowerCase();
}

export function seasonRefFromLeague(
  leagueId: string,
  league: SleeperLeagueLike,
): SleeperSeasonRef | null {
  const year = parseSeasonYear(league.season);
  if (year == null) return null;
  return {
    year,
    sleeperLeagueId: leagueId,
    status: league.status ?? null,
    name: league.name?.trim() || null,
    previousLeagueId: asSleeperId(league.previous_league_id),
  };
}

export function yearsToScan(options: {
  knownYears: number[];
  currentNflYear: number | null;
}): number[] {
  const years = new Set<number>();
  for (const year of options.knownYears) {
    if (year >= MIN_SLEEPER_SEASON && year <= 2100) years.add(year);
  }
  const maxKnown = options.knownYears.length > 0
    ? Math.max(...options.knownYears)
    : null;
  const current = options.currentNflYear;
  const bounds = [
    maxKnown,
    current != null && current >= MIN_SLEEPER_SEASON ? current : null,
  ].filter((year): year is number => year != null);
  if (bounds.length > 0) {
    const to = Math.max(...bounds);
    for (let year = MIN_SLEEPER_SEASON; year <= to; year++) years.add(year);
  }
  return [...years].sort((a, b) => b - a);
}

export function leagueBelongsToChain(options: {
  candidate: SleeperSeasonRef;
  knownIds: Set<string>;
  knownPreviousIds: Set<string>;
  leagueName: string | null;
}): boolean {
  if (options.knownIds.has(options.candidate.sleeperLeagueId)) return true;
  if (
    options.candidate.previousLeagueId &&
    options.knownIds.has(options.candidate.previousLeagueId)
  ) {
    return true;
  }
  if (options.knownPreviousIds.has(options.candidate.sleeperLeagueId)) {
    return true;
  }
  const expected = normalizeLeagueName(options.leagueName);
  const actual = normalizeLeagueName(options.candidate.name);
  return expected.length > 0 && actual.length > 0 && expected === actual;
}

export function mergeSeasonRefs(
  seasons: SleeperSeasonRef[],
): SleeperSeasonRef[] {
  const byYear = new Map<number, SleeperSeasonRef>();
  for (const season of seasons) {
    const existing = byYear.get(season.year);
    if (!existing) {
      byYear.set(season.year, season);
      continue;
    }
    // Bevorzuge den Eintrag mit previous_league_id, sonst den ersten.
    if (!existing.previousLeagueId && season.previousLeagueId) {
      byYear.set(season.year, season);
    }
  }
  return [...byYear.values()].sort((a, b) => b.year - a.year);
}

export function collectKnownIds(seasons: SleeperSeasonRef[]): {
  ids: Set<string>;
  previousIds: Set<string>;
} {
  const ids = new Set<string>();
  const previousIds = new Set<string>();
  for (const season of seasons) {
    ids.add(season.sleeperLeagueId);
    if (season.previousLeagueId) previousIds.add(season.previousLeagueId);
  }
  return { ids, previousIds };
}

/** Wählt Commissioner zuerst, danach weitere Mitglieder, ohne Duplikate. */
export function pickDiscoveryUserIds(
  users: Array<{ user_id?: string | null; is_owner?: boolean | null }>,
  limit = 3,
): string[] {
  const owners: string[] = [];
  const others: string[] = [];
  for (const user of users) {
    const id = asSleeperId(user.user_id);
    if (!id) continue;
    if (user.is_owner) owners.push(id);
    else others.push(id);
  }
  const ordered = [...owners, ...others];
  const unique: string[] = [];
  for (const id of ordered) {
    if (!unique.includes(id)) unique.push(id);
    if (unique.length >= limit) break;
  }
  return unique;
}
