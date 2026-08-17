import 'package:sunday_madness_official/features/import/domain/entities/sleeper_available_season.dart';

/// Ergebnis eines Sleeper-Syncs über die Edge Function `import_sleeper`.
///
/// Importiert Saisons, Tabelle (`season_entries`), wöchentliche Matchups
/// und abgeschlossene Trades. Nur dokumentierte Sleeper-Endpoints.
class SleeperSyncResult {
  const SleeperSyncResult({
    required this.seasonCount,
    required this.matchupCount,
    required this.managerCount,
    required this.years,
    this.tradeCount = 0,
  });

  final int seasonCount;
  final int matchupCount;
  final int managerCount;
  final int tradeCount;
  final List<int> years;
}

abstract class SleeperImportRepository {
  /// Listet verfügbare Saisons über die Sleeper-`previous_league_id`-Kette.
  Future<List<SleeperAvailableSeason>> listAvailableSeasons({
    required String leagueId,
  });

  /// Importiert die ausgewählten Jahre (oder alle, wenn [years] null).
  Future<SleeperSyncResult> syncFromSleeper({
    required String leagueId,
    List<int>? years,
    bool importHistory = true,
  });
}
