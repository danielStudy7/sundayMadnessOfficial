import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/import/domain/sleeper_season_discovery.dart';

void main() {
  group('SleeperSeasonDiscovery', () {
    test('läuft die previous_league_id-Kette rückwärts ohne festes Jahr', () {
      final seasons = SleeperSeasonDiscovery.discoverFromCatalog(
        startId: 'lg-2026',
        currentNflYear: 2026,
        leaguesById: {
          'lg-2026': {
            'season': '2026',
            'name': 'Sunday Madness',
            'previous_league_id': 'lg-2025',
            'status': 'in_season',
          },
          'lg-2025': {
            'season': '2025',
            'name': 'Sunday Madness',
            'previous_league_id': 'lg-2023',
            'status': 'complete',
          },
          'lg-2023': {
            'season': '2023',
            'name': 'Sunday Madness',
            'previous_league_id': '0',
            'status': 'complete',
          },
        },
        userLeagues: const {},
      );

      expect(seasons.map((s) => s.year), [2026, 2025, 2023]);
      expect(seasons.any((s) => s.year == 2024), isFalse);
    });

    test(
      'findet neuere Saisons, wenn external_id auf einer alten Liga steht',
      () {
        final seasons = SleeperSeasonDiscovery.discoverFromCatalog(
          startId: 'lg-old',
          currentNflYear: 2026,
          leaguesById: {
            'lg-old': {
              'season': '2022',
              'name': 'Alpha League',
              'previous_league_id': null,
              'status': 'complete',
            },
          },
          userLeagues: {
            'user-1': {
              2022: [
                {
                  'league_id': 'lg-old',
                  'season': '2022',
                  'name': 'Alpha League',
                  'previous_league_id': null,
                },
              ],
              2025: [
                {
                  'league_id': 'lg-2025',
                  'season': '2025',
                  'name': 'Alpha League',
                  'previous_league_id': 'lg-old',
                },
              ],
              2026: [
                {
                  'league_id': 'lg-2026',
                  'season': '2026',
                  'name': 'Alpha League',
                  'previous_league_id': 'lg-2025',
                },
                {
                  'league_id': 'other',
                  'season': '2026',
                  'name': 'Fremde Liga',
                  'previous_league_id': null,
                },
              ],
            },
          },
        );

        expect(seasons.map((s) => s.year), [2026, 2025, 2022]);
        expect(seasons.map((s) => s.sleeperLeagueId), isNot(contains('other')));
      },
    );

    test('nimmt bei fehlender Kette Ligen mit gleichem Namen auf', () {
      final seasons = SleeperSeasonDiscovery.discoverFromCatalog(
        startId: 'lg-a',
        currentNflYear: 2025,
        leaguesById: {
          'lg-a': {
            'season': '2025',
            'name': 'Redraft Crew',
            'previous_league_id': null,
          },
        },
        userLeagues: {
          'owner': {
            2024: [
              {
                'league_id': 'lg-b',
                'season': '2024',
                'name': 'Redraft Crew',
                'previous_league_id': null,
              },
            ],
          },
        },
      );

      expect(seasons.map((s) => s.year), [2025, 2024]);
    });

    test('injiziert kein Jahr, das nicht zur Liga gehört', () {
      final years = SleeperSeasonDiscovery.yearsToScan(
        knownYears: const [2021, 2022],
        currentNflYear: 2022,
      );
      expect(years, isNot(contains(2024)));
      expect(years, containsAll([2022, 2021]));
    });
  });
}
