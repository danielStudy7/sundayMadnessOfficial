import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/dashboard/data/mappers/dashboard_mappers.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';

void main() {
  group('DashboardMappers.sortStandings', () {
    test('sortiert nach regular_season_rank, nulls last', () {
      final sorted = DashboardMappers.sortStandings(const [
        StandingRow(
          managerId: 'c',
          displayName: 'C',
          wins: 1,
          losses: 0,
          ties: 0,
          pointsFor: 100,
          pointsAgainst: 50,
          madePlayoffs: false,
        ),
        StandingRow(
          managerId: 'b',
          displayName: 'B',
          wins: 8,
          losses: 5,
          ties: 0,
          pointsFor: 900,
          pointsAgainst: 800,
          madePlayoffs: true,
          regularSeasonRank: 2,
        ),
        StandingRow(
          managerId: 'a',
          displayName: 'A',
          wins: 10,
          losses: 3,
          ties: 0,
          pointsFor: 1100,
          pointsAgainst: 900,
          madePlayoffs: true,
          regularSeasonRank: 1,
        ),
      ]);

      expect(sorted.map((r) => r.managerId), ['a', 'b', 'c']);
    });

    test('fällt ohne Rang auf Record (Wins, dann PF) zurück', () {
      final sorted = DashboardMappers.sortStandings(const [
        StandingRow(
          managerId: 'low',
          displayName: 'Low',
          wins: 5,
          losses: 8,
          ties: 0,
          pointsFor: 1200,
          pointsAgainst: 1000,
          madePlayoffs: false,
        ),
        StandingRow(
          managerId: 'high-pf',
          displayName: 'High PF',
          wins: 8,
          losses: 5,
          ties: 0,
          pointsFor: 1300,
          pointsAgainst: 1000,
          madePlayoffs: true,
        ),
        StandingRow(
          managerId: 'tied-wins',
          displayName: 'Tied',
          wins: 8,
          losses: 5,
          ties: 0,
          pointsFor: 1100,
          pointsAgainst: 1000,
          madePlayoffs: true,
        ),
      ]);

      expect(sorted.map((r) => r.managerId), ['high-pf', 'tied-wins', 'low']);
    });
  });

  group('DashboardMappers.standingRow', () {
    test('mapped Embed und Zahlen korrekt', () {
      final row = DashboardMappers.standingRow({
        'manager_id': 'm1',
        'wins': 10,
        'losses': 3,
        'ties': 1,
        'points_for': 1450.5,
        'points_against': 1200,
        'made_playoffs': true,
        'regular_season_rank': 1,
        'final_rank': 1,
        'managers': {'display_name': 'Alice'},
      });

      expect(row.displayName, 'Alice');
      expect(row.record, '10-3-1');
      expect(row.displayRank, 1);
      expect(row.pointsFor, 1450.5);
    });
  });

  group('DashboardMappers.topScorerFromStats', () {
    test('wählt höchsten PPG innerhalb der Liga', () {
      final highlight = DashboardMappers.topScorerFromStats(
        [
          {
            'manager_id': 'out',
            'display_name': 'Outsider',
            'ppg': 200.0,
          },
          {
            'manager_id': 'm2',
            'display_name': 'Bob',
            'ppg': 105.2,
          },
          {
            'manager_id': 'm1',
            'display_name': 'Alice',
            'ppg': 112.3,
          },
        ],
        {'m1', 'm2'},
      );

      expect(highlight?.managerId, 'm1');
      expect(highlight?.value, 112.3);
      expect(highlight?.valueLabel, 'PPG');
    });
  });

  group('DashboardMappers.goatFromRanking', () {
    test('nimmt den ersten Liga-Manager der View-Reihenfolge', () {
      final highlight = DashboardMappers.goatFromRanking(
        [
          {
            'manager_id': 'out',
            'display_name': 'Outsider',
            'goat_score': 999.0,
          },
          {
            'manager_id': 'm2',
            'display_name': 'Bob',
            'goat_score': 88.5,
          },
          {
            'manager_id': 'm1',
            'display_name': 'Alice',
            'goat_score': 70.0,
          },
        ],
        {'m1', 'm2'},
      );

      expect(highlight?.managerId, 'm2');
      expect(highlight?.value, 88.5);
      expect(highlight?.valueLabel, 'Score');
    });
  });

  group('DashboardMappers.seasonTopScorerFromStandings', () {
    test('wählt höchste Points-For', () {
      final highlight = DashboardMappers.seasonTopScorerFromStandings(const [
        StandingRow(
          managerId: 'm1',
          displayName: 'Alice',
          wins: 8,
          losses: 5,
          ties: 0,
          pointsFor: 1200,
          pointsAgainst: 1100,
          madePlayoffs: true,
        ),
        StandingRow(
          managerId: 'm2',
          displayName: 'Bob',
          wins: 10,
          losses: 3,
          ties: 0,
          pointsFor: 1450.5,
          pointsAgainst: 1200,
          madePlayoffs: true,
        ),
      ]);

      expect(highlight?.managerId, 'm2');
      expect(highlight?.value, 1450.5);
      expect(highlight?.valueLabel, 'PF');
    });
  });
}
