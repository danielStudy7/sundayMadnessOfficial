import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';

/// Alle Methoden werfen bei Fehlern eine [StatsFailure].
abstract interface class StatsRepository {
  /// All-Time, GOAT, Luck Index und Rivalitäten für eine Liga.
  Future<LeagueStats> fetchLeagueStats(String leagueId);
}
