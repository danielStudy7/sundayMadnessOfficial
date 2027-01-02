/** Entscheidungen für den inkrementellen Sleeper-Sync. */

export interface ExistingMatchup {
  id: string;
  week: number;
  homeManagerId: string;
  awayManagerId: string;
  isFinal: boolean;
}

export interface IncomingMatchup {
  week: number;
  homeManagerId: string;
  awayManagerId: string;
  homePoints: number;
  awayPoints: number;
  isFinal: boolean;
  isPlayoff: boolean;
  isConsolation: boolean;
}

export type MatchupWriteAction =
  | { type: "insert"; row: IncomingMatchup }
  | { type: "update_open"; existingId: string; row: IncomingMatchup }
  | { type: "skip_final"; existingId: string }
  | { type: "skip_complete_season"; existingId: string };

export function unorderedPairKey(
  week: number,
  managerA: string,
  managerB: string,
): string {
  return managerA < managerB
    ? `${week}:${managerA}:${managerB}`
    : `${week}:${managerB}:${managerA}`;
}

export function indexExistingMatchups(
  rows: ExistingMatchup[],
): Map<string, ExistingMatchup> {
  const map = new Map<string, ExistingMatchup>();
  for (const row of rows) {
    map.set(
      unorderedPairKey(row.week, row.homeManagerId, row.awayManagerId),
      row,
    );
  }
  return map;
}

export function decideMatchupWrite(options: {
  incoming: IncomingMatchup;
  existing: ExistingMatchup | undefined;
  seasonCompleteLocally: boolean;
}): MatchupWriteAction {
  const { incoming, existing, seasonCompleteLocally } = options;
  if (!existing) {
    if (seasonCompleteLocally) {
      return { type: "skip_complete_season", existingId: "" };
    }
    return { type: "insert", row: incoming };
  }
  if (existing.isFinal) {
    return { type: "skip_final", existingId: existing.id };
  }
  if (seasonCompleteLocally) {
    return { type: "skip_complete_season", existingId: existing.id };
  }
  return { type: "update_open", existingId: existing.id, row: incoming };
}

export function pointsForExistingSides(
  existing: ExistingMatchup,
  incoming: IncomingMatchup,
): { homePoints: number; awayPoints: number } {
  const byManager = new Map<string, number>([
    [incoming.homeManagerId, incoming.homePoints],
    [incoming.awayManagerId, incoming.awayPoints],
  ]);
  return {
    homePoints: byManager.get(existing.homeManagerId) ?? incoming.homePoints,
    awayPoints: byManager.get(existing.awayManagerId) ?? incoming.awayPoints,
  };
}

export function shouldSkipExistingTrade(
  existingTradeId: string | null | undefined,
): boolean {
  return existingTradeId != null && existingTradeId.length > 0;
}

export function shouldSkipCompleteSeasonOverwrite(
  existing: { isComplete: boolean } | null,
): boolean {
  return existing?.isComplete === true;
}

export function shouldInsertSeasonEntry(
  existingManagerIds: Set<string>,
  managerId: string,
  seasonCompleteLocally: boolean,
): boolean {
  if (!seasonCompleteLocally) return true;
  return !existingManagerIds.has(managerId);
}
