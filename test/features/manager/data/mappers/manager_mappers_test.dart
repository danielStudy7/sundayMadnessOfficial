import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/manager/data/mappers/manager_mappers.dart';

void main() {
  group('ManagerMappers.info', () {
    test('mappt Manager-Row', () {
      final info = ManagerMappers.info({
        'id': 'm1',
        'display_name': 'Alice',
        'full_name': 'Alice Example',
        'avatar_url': 'https://example.com/a.png',
        'status': 'active',
      });

      expect(info.id, 'm1');
      expect(info.displayName, 'Alice');
      expect(info.fullName, 'Alice Example');
      expect(info.avatarUrl, 'https://example.com/a.png');
      expect(info.status, 'active');
      expect(info.initial, 'A');
    });

    test('ersetzt fehlenden Namen und Status', () {
      final info = ManagerMappers.info({
        'id': 'm2',
        'display_name': null,
        'status': null,
      });

      expect(info.displayName, 'Unbekannt');
      expect(info.status, 'active');
      expect(info.initial, 'U');
    });

    test('leitet Status aus is_active ab wenn status fehlt', () {
      final info = ManagerMappers.info({
        'id': 'm3',
        'display_name': 'Bob',
        'is_active': false,
      });

      expect(info.status, 'ausgetreten');
      expect(info.isAusgetreten, isTrue);
    });
  });

  group('ManagerMappers.trophyRoom', () {
    test('mappt View-Row', () {
      final room = ManagerMappers.trophyRoom({
        'championships': 2,
        'runner_ups': 1,
        'toilet_bowls': 0,
        'regular_season_titles': 3,
      });

      expect(room.championships, 2);
      expect(room.runnerUps, 1);
      expect(room.toiletBowls, 0);
      expect(room.regularSeasonTitles, 3);
      expect(room.hasAny, isTrue);
    });

    test('parst num-Werte und liefert empty bei null', () {
      final room = ManagerMappers.trophyRoom({
        'championships': 1.0,
        'runner_ups': 0.0,
        'toilet_bowls': 2.0,
        'regular_season_titles': 0.0,
      });

      expect(room.championships, 1);
      expect(room.toiletBowls, 2);
      expect(ManagerMappers.trophyRoom(null).hasAny, isFalse);
    });
  });

  group('ManagerMappers.allTimeStats', () {
    test('mappt View-Row inkl. nullable Kennzahlen', () {
      final stats = ManagerMappers.allTimeStats({
        'seasons': 5,
        'total_pf': 5500.5,
        'total_pa': 4800,
        'wins': 40,
        'losses': 25,
        'ties': 1,
        'games': 66,
        'ppg': 110.2,
        'papg': 98.5,
        'win_pct': 0.615,
        'playoff_appearances': 4,
      });

      expect(stats.seasons, 5);
      expect(stats.totalPf, 5500.5);
      expect(stats.totalPa, 4800);
      expect(stats.wins, 40);
      expect(stats.ppg, 110.2);
      expect(stats.winPct, 0.615);
      expect(stats.playoffAppearances, 4);
      expect(stats.hasData, isTrue);
    });

    test('liefert empty bei null', () {
      expect(ManagerMappers.allTimeStats(null).hasData, isFalse);
    });
  });

  group('ManagerMappers.careerRanks', () {
    test('mappt, filtert und sortiert nach Jahr', () {
      final points = ManagerMappers.careerRanks([
        {
          'final_rank': 2,
          'seasons': {'year': 2023},
        },
        {
          'final_rank': null,
          'seasons': {'year': 2020},
        },
        {
          'final_rank': 1.0,
          'seasons': {'year': 2021},
        },
        {
          'final_rank': 4,
          'seasons': {'year': 2022},
        },
      ]);

      expect(points, hasLength(3));
      expect(points[0].year, 2021);
      expect(points[0].finalRank, 1);
      expect(points[1].year, 2022);
      expect(points[1].finalRank, 4);
      expect(points[2].year, 2023);
      expect(points[2].finalRank, 2);
    });

    test('überspringt Einträge ohne Jahr oder ungültigen Rang', () {
      final points = ManagerMappers.careerRanks([
        {'final_rank': 0, 'seasons': {'year': 2021}},
        {'final_rank': 3, 'seasons': null},
        {'final_rank': -1, 'seasons': {'year': 2022}},
      ]);

      expect(points, isEmpty);
    });
  });
}
