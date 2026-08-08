import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';

/// Verliehenes Badge: `manager_achievements` + `achievements`.
class ManagerBadge {
  const ManagerBadge({
    required this.id,
    required this.achievement,
    this.seasonId,
    this.seasonYear,
    this.earnedAt,
  });

  final String id;
  final AchievementDef achievement;
  final String? seasonId;
  final int? seasonYear;
  final DateTime? earnedAt;
}
