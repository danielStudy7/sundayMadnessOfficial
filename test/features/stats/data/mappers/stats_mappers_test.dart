import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_mappers.dart';

void main() {
  group('StatsMappers.goatRanking', () {
    test('mappt Felder und behält die View-Reihenfolge', () {
      final rows = StatsMappers.goatRanking([
        {
          'manager_id': 'm1',
          'display_name': 'Alice',
          'championships': 2,
          'win_pct': 0.65,
          'ppg': 110.5,
          'playoff_appearances': 4,
          'goat_score': 150.2,
        },
        {
          'manager_id': 'm2',
          'display_name': null,
          'championships': 0,
          'win_pct': null,
          'ppg': null,
          'playoff_appearances': 1,
          'goat_score': 12,
        },
      ]);

      expect(rows, hasLength(2));
      expect(rows.first.displayName, 'Alice');
      expect(rows.first.titlesContribution, 80);
      expect(rows.first.playoffsContribution, 20);
      expect(rows.first.winPctContribution, closeTo(39, 0.001));
      expect(rows.last.displayName, 'Unbekannt');
      expect(rows.last.winPctContribution, isNull);
    });

    test('überspringt Rows ohne manager_id', () {
      final rows = StatsMappers.goatRanking([
        {'display_name': 'Kaputt', 'goat_score': 10},
      ]);

      expect(rows, isEmpty);
    });
  });

  group('StatsMappers.luckIndex', () {
    test('mappt Luck-Werte', () {
      final rows = StatsMappers.luckIndex([
        {
          'manager_id': 'm1',
          'display_name': 'Alice',
          'actual_win_pct': 0.6,
          'expected_win_pct': 0.5,
          'luck': 0.1,
        },
      ]);

      expect(rows, hasLength(1));
      expect(rows.single.luck, 0.1);
      expect(rows.single.isLucky, isTrue);
    });
  });

  group('StatsMappers.allTime', () {
    test('sortiert alphabetisch und mappt Karriere-Werte', () {
      final rows = StatsMappers.allTime([
        {
          'manager_id': 'm2',
          'display_name': 'bob',
          'seasons': 2,
          'total_pf': 2100.5,
          'total_pa': 2200,
          'wins': 12,
          'losses': 14,
          'ties': 0,
          'games': 26,
          'ppg': 80.8,
          'papg': 84.6,
          'win_pct': 0.462,
          'playoff_appearances': 1,
        },
        {
          'manager_id': 'm3',
          'display_name': 'Älex',
          'seasons': 1,
          'total_pf': 1000,
          'total_pa': 1100,
          'wins': 5,
          'losses': 8,
          'ties': 1,
          'games': 14,
          'ppg': null,
          'papg': null,
          'win_pct': null,
          'playoff_appearances': 0,
        },
        {
          'manager_id': 'm1',
          'display_name': null,
          'seasons': 3,
          'total_pf': 3000,
          'total_pa': 2900,
          'wins': 20,
          'losses': 19,
          'ties': 0,
          'games': 39,
          'ppg': 76.9,
          'papg': 74.4,
          'win_pct': 0.513,
          'playoff_appearances': 2,
        },
      ]);

      // Älex vor bob (Umlaut-Faltung), Unbekannt zuletzt.
      expect(rows.map((row) => row.displayName), ['Älex', 'bob', 'Unbekannt']);
      expect(rows[1].ppg, 80.8);
      expect(rows[1].papg, 84.6);
      expect(rows[1].record, '12–14');
      expect(rows[1].pointsDiffPerGame, closeTo(-3.8, 0.001));
      expect(rows.first.record, '5–8–1');
      expect(rows.first.winPct, isNull);
      expect(rows.first.pointsDiffPerGame, isNull);
    });
  });

  group('StatsMappers.rivalries', () {
    test('übernimmt die Namen aus der View', () {
      final rows = StatsMappers.rivalries([
        {
          'manager_a': 'm1',
          'manager_b': 'm2',
          'manager_a_name': 'Alice',
          'manager_b_name': 'Bob',
          'total_games': 12,
          'balance': 2,
        },
        {
          'manager_a': 'm2',
          'manager_b': 'm3',
          'manager_a_name': 'Bob',
          'manager_b_name': null,
          'total_games': 8,
          'balance': 1,
        },
      ]);

      expect(rows, hasLength(2));
      expect(rows.first.managerAName, 'Alice');
      expect(rows.first.managerBName, 'Bob');
      expect(rows.last.managerAName, 'Bob');
      expect(rows.last.managerBName, 'Unbekannt');
      expect(rows.last.totalGames, 8);
    });
  });
}
