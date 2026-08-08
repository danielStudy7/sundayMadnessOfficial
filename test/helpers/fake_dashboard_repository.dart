import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_season.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';
import 'package:sunday_madness_official/features/dashboard/domain/repositories/dashboard_repository.dart';

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({LeagueDashboard? dashboard})
      : _dashboard = dashboard ??
            const LeagueDashboard(
              leagueId: '42',
              seasons: [
                DashboardSeason(id: 'season-1', year: 2025, isComplete: true),
              ],
              selectedSeasonId: 'season-1',
              seasonYear: 2025,
              seasonComplete: true,
              standings: [
                StandingRow(
                  managerId: 'm1',
                  displayName: 'Alice',
                  wins: 10,
                  losses: 3,
                  ties: 0,
                  pointsFor: 1450.5,
                  pointsAgainst: 1200,
                  madePlayoffs: true,
                  regularSeasonRank: 1,
                ),
              ],
              allTimeTopScorer: DashboardHighlight(
                managerId: 'm1',
                displayName: 'Alice',
                value: 112.3,
                valueLabel: 'PPG',
              ),
              goat: DashboardHighlight(
                managerId: 'm1',
                displayName: 'Alice',
                value: 88.5,
                valueLabel: 'Score',
              ),
              seasonChampion: DashboardHighlight(
                managerId: 'm1',
                displayName: 'Alice',
              ),
              seasonTopScorer: DashboardHighlight(
                managerId: 'm1',
                displayName: 'Alice',
                value: 1450.5,
                valueLabel: 'PF',
              ),
            );

  LeagueDashboard _dashboard;

  set dashboard(LeagueDashboard value) => _dashboard = value;

  @override
  Future<LeagueDashboard> fetchDashboard(
    String leagueId, {
    String? seasonId,
  }) async {
    return LeagueDashboard(
      leagueId: leagueId,
      seasons: _dashboard.seasons,
      selectedSeasonId: seasonId ?? _dashboard.selectedSeasonId,
      seasonYear: _dashboard.seasonYear,
      seasonComplete: _dashboard.seasonComplete,
      standings: _dashboard.standings,
      allTimeTopScorer: _dashboard.allTimeTopScorer,
      goat: _dashboard.goat,
      seasonChampion: _dashboard.seasonChampion,
      seasonTopScorer: _dashboard.seasonTopScorer,
    );
  }
}
