import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/achievements/data/supabase/supabase_achievements_repository.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/award_season_option.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';
import 'package:sunday_madness_official/features/achievements/domain/repositories/achievements_repository.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';

final achievementsRepositoryProvider = Provider<AchievementsRepository>((ref) {
  return SupabaseAchievementsRepository();
});

final achievementCatalogProvider =
    FutureProvider<List<AchievementDef>>((ref) {
  ref.watch(currentUserProvider);
  return ref.watch(achievementsRepositoryProvider).fetchCatalog();
});

final managerBadgesProvider =
    FutureProvider.family<List<ManagerBadge>, String>((ref, managerId) {
  ref.watch(currentUserProvider);
  return ref.watch(achievementsRepositoryProvider).fetchManagerBadges(managerId);
});

final awardableSeasonsProvider =
    FutureProvider<List<AwardSeasonOption>>((ref) {
  ref.watch(currentUserProvider);
  return ref.watch(achievementsRepositoryProvider).fetchAwardableSeasons();
});

/// True, wenn der User in mind. einer Liga Owner/Admin ist.
final canAwardBadgesProvider = Provider<bool>((ref) {
  final memberships = ref.watch(myLeaguesProvider).asData?.value;
  if (memberships == null) {
    return false;
  }
  for (final membership in memberships) {
    if (membership.role.canManageLeague) {
      return true;
    }
  }
  return false;
});
