import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/seasons/data/mappers/season_mappers.dart';

void main() {
  group('SeasonMappers', () {
    test('mappt Season-Row inkl. Ehren', () {
      final season = SeasonMappers.season({
        'id': 's1',
        'league_id': 'l1',
        'year': 2019,
        'is_complete': true,
        'regular_season_games': 13,
        'num_teams': 10,
        'champion_id': 'm1',
        'runner_up_id': 'm2',
        'toilet_bowl_id': 'm3',
      });

      expect(season.year, 2019);
      expect(season.isComplete, isTrue);
      expect(season.championId, 'm1');
      expect(season.regularSeasonGames, 13);
    });

    test('mappt Matchup für Standings (Playoff zählt nicht)', () {
      final matchup = SeasonMappers.matchup({
        'home_manager_id': 'h',
        'away_manager_id': 'a',
        'home_points': 12.5,
        'away_points': 10,
        'is_final': true,
        'is_playoff': true,
        'is_consolation': false,
      });

      expect(matchup.homePoints, 12.5);
      expect(matchup.countsForStandings, isFalse);
    });
  });
}
