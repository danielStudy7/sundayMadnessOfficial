/// Ergebnis eines Sleeper-Syncs über die Edge Function `import_sleeper`.
class SleeperSyncResult {
  const SleeperSyncResult({
    required this.seasonCount,
    required this.matchupCount,
    required this.managerCount,
    required this.years,
  });

  final int seasonCount;
  final int matchupCount;
  final int managerCount;
  final List<int> years;
}

abstract class SleeperImportRepository {
  /// Ruft die Edge Function auf; erfordert owner/admin und `external_id`.
  Future<SleeperSyncResult> syncFromSleeper({
    required String leagueId,
    bool importHistory = true,
  });
}
