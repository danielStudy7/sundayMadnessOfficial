import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_mappers.dart';

void main() {
  const leagueIds = {'m1', 'm2', 'm3'};

  group('StatsMappers.goatRanking', () {
    test('filtert auf Liga-Manager und mappt Felder', () {
      final rows = StatsMappers.goatRanking(
        [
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
            'manager_id': 'outsider',
            'display_name': 'Other',
            'championships': 9,
            'win_pct': 0.9,
            'ppg': 130,
            'playoff_appearances': 10,
            'goat_score': 999,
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
        ],
        leagueIds,
      );

      expect(rows, hasLength(2));
      expect(rows.first.displayName, 'Alice');
      expect(rows.first.titlesContribution, 80);
      expect(rows.first.playoffsContribution, 20);
      expect(rows.first.winPctContribution, closeTo(39, 0.001));
      expect(rows.last.displayName, 'Unbekannt');
      expect(rows.last.winPctContribution, isNull);
    });
  });

  group('StatsMappers.luckIndex', () {
    test('filtert und mappt Luck-Werte', () {
      final rows = StatsMappers.luckIndex(
        [
          {
            'manager_id': 'm1',
            'display_name': 'Alice',
            'actual_win_pct': 0.6,
            'expected_win_pct': 0.5,
            'luck': 0.1,
          },
          {
            'manager_id': 'outsider',
            'display_name': 'X',
            'luck': 0.9,
          },
        ],
        leagueIds,
      );

      expect(rows, hasLength(1));
      expect(rows.single.luck, 0.1);
      expect(rows.single.isLucky, isTrue);
    });
  });

  group('StatsMappers.toiletBowl', () {
    test('filtert und mappt Finish-Werte', () {
      final rows = StatsMappers.toiletBowl(
        [
          {
            'manager_id': 'm3',
            'display_name': 'Charlie',
            'last_places': 3,
            'best_finish': 2,
            'avg_finish': 5.5,
          },
        ],
        leagueIds,
      );

      expect(rows.single.lastPlaces, 3);
      expect(rows.single.bestFinish, 2);
      expect(rows.single.avgFinish, 5.5);
    });
  });

  group('StatsMappers.rivalries', () {
    test('filtert Paare und löst Namen auf', () {
      final rows = StatsMappers.rivalries(
        [
          {
            'manager_a': 'm1',
            'manager_b': 'm2',
            'total_games': 12,
            'balance': 2,
          },
          {
            'manager_a': 'm1',
            'manager_b': 'outsider',
            'total_games': 20,
            'balance': 0,
          },
          {
            'manager_a': 'm2',
            'manager_b': 'm3',
            'total_games': 8,
            'balance': 1,
          },
        ],
        leagueIds,
        const {
          'm1': 'Alice',
          'm2': 'Bob',
          // m3 fehlt absichtlich → Unbekannt
        },
      );

      expect(rows, hasLength(2));
      expect(rows.first.managerAName, 'Alice');
      expect(rows.first.managerBName, 'Bob');
      expect(rows.last.managerAName, 'Bob');
      expect(rows.last.managerBName, 'Unbekannt');
      expect(rows.last.totalGames, 8);
    });
  });
}
