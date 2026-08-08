import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/award_season_option.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';

/// Übersetzt PostgREST-Rows für Achievements / Badges.
abstract final class AchievementMappers {
  static AchievementDef def(Map<String, dynamic> row) {
    return AchievementDef(
      id: row['id'] as String,
      code: row['code'] as String,
      name: (row['name'] as String?) ?? 'Badge',
      description: row['description'] as String?,
      icon: row['icon'] as String?,
      category: row['category'] as String?,
      isAuto: (row['is_auto'] as bool?) ?? true,
    );
  }

  static ManagerBadge badge(Map<String, dynamic> row) {
    final achievement = row['achievements'];
    final achievementMap = achievement is Map
        ? Map<String, dynamic>.from(achievement)
        : <String, dynamic>{};

    final seasons = row['seasons'];
    final seasonsMap =
        seasons is Map ? Map<String, dynamic>.from(seasons) : null;

    return ManagerBadge(
      id: row['id'] as String,
      achievement: def({
        'id': achievementMap['id'] ?? row['achievement_id'],
        'code': achievementMap['code'] ?? 'unknown',
        'name': achievementMap['name'] ?? 'Badge',
        'description': achievementMap['description'],
        'icon': achievementMap['icon'],
        'category': achievementMap['category'],
        'is_auto': achievementMap['is_auto'],
      }),
      seasonId: row['season_id'] as String?,
      seasonYear: asIntOrNull(seasonsMap?['year']),
      earnedAt: asDateTime(row['earned_at']),
    );
  }

  static AwardSeasonOption awardSeason(Map<String, dynamic> row) {
    final leagues = row['leagues'];
    final leaguesMap =
        leagues is Map ? Map<String, dynamic>.from(leagues) : null;
    return AwardSeasonOption(
      id: row['id'] as String,
      year: asInt(row['year']),
      leagueName: (leaguesMap?['name'] as String?) ?? 'Liga',
    );
  }

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  static int? asIntOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return null;
  }

  static DateTime? asDateTime(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
