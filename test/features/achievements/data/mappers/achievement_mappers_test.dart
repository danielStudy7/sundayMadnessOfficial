import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/achievements/data/mappers/achievement_mappers.dart';

void main() {
  group('AchievementMappers.def', () {
    test('mappt Katalog-Row', () {
      final def = AchievementMappers.def({
        'id': 'a1',
        'code': 'champion',
        'name': 'Champion',
        'description': 'Playoff-Sieg',
        'icon': null,
        'category': 'season',
        'is_auto': true,
      });

      expect(def.id, 'a1');
      expect(def.code, 'champion');
      expect(def.name, 'Champion');
      expect(def.category, 'season');
      expect(def.isAuto, isTrue);
    });
  });

  group('AchievementMappers.badge', () {
    test('mappt Join aus manager_achievements', () {
      final badge = AchievementMappers.badge({
        'id': 'ma1',
        'achievement_id': 'a1',
        'season_id': 's1',
        'earned_at': '2024-01-15T12:00:00Z',
        'achievements': {
          'id': 'a1',
          'code': 'goat',
          'name': 'The GOAT',
          'description': 'Platz 1',
          'category': 'career',
          'is_auto': true,
        },
        'seasons': {'year': 2023},
      });

      expect(badge.id, 'ma1');
      expect(badge.achievement.code, 'goat');
      expect(badge.seasonYear, 2023);
      expect(badge.earnedAt, isNotNull);
    });

    test('ohne Saison und ohne Embed', () {
      final badge = AchievementMappers.badge({
        'id': 'ma2',
        'achievement_id': 'a2',
        'season_id': null,
        'earned_at': null,
        'achievements': null,
      });

      expect(badge.achievement.id, 'a2');
      expect(badge.achievement.name, 'Badge');
      expect(badge.seasonYear, isNull);
    });
  });
}
