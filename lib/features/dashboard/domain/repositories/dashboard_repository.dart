import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';

/// Alle Methoden werfen bei Fehlern eine [DashboardFailure].
abstract interface class DashboardRepository {
  /// Liga-Dashboard: All-Time-Highlights + Tabelle/Highlights der gewählten Saison.
  ///
  /// [seasonId] null → neueste Saison.
  Future<LeagueDashboard> fetchDashboard(
    String leagueId, {
    String? seasonId,
  });
}
