import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/award_season_option.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';

/// Alle Methoden werfen bei Fehlern eine [AchievementFailure].
abstract interface class AchievementsRepository {
  /// Alle Badges aus dem Katalog (`achievements`).
  Future<List<AchievementDef>> fetchCatalog();

  /// Verliehene Badges eines Managers inkl. Achievement-Details.
  Future<List<ManagerBadge>> fetchManagerBadges(String managerId);

  /// Saisons in Ligen, die der aktuelle User als Admin verwalten darf.
  Future<List<AwardSeasonOption>> fetchAwardableSeasons();

  /// Badge manuell verleihen (`manager_achievements` Insert).
  Future<void> awardBadge({
    required String managerId,
    required String achievementId,
    String? seasonId,
  });
}
