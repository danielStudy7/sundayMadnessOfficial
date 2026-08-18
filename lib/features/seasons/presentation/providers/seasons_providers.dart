import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/achievements/presentation/providers/achievements_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/seasons/data/supabase/supabase_seasons_repository.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/repositories/seasons_repository.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/what_if/presentation/providers/what_if_providers.dart';

final seasonsRepositoryProvider = Provider<SeasonsRepository>((ref) {
  return SupabaseSeasonsRepository();
});

final leagueSeasonsProvider =
    FutureProvider.family<List<LeagueSeason>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(seasonsRepositoryProvider).fetchSeasons(leagueId);
});

final seasonProvider =
    FutureProvider.family<LeagueSeason, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(seasonsRepositoryProvider).fetchSeason(seasonId);
});

final seasonParticipantsProvider =
    FutureProvider.family<List<SeasonParticipant>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(seasonsRepositoryProvider).fetchParticipants(seasonId);
});

final eligibleManagersProvider =
    FutureProvider.family<List<SeasonManagerOption>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(seasonsRepositoryProvider).fetchEligibleManagers(leagueId);
});

/// Invalidiert Saison-abhängige Caches nach Admin-Writes.
void invalidateLeagueSeasonCaches(
  WidgetRef ref, {
  required String leagueId,
  String? seasonId,
}) {
  ref
    ..invalidate(leagueSeasonsProvider(leagueId))
    ..invalidate(dashboardProvider(leagueId))
    ..invalidate(matchupSeasonsProvider(leagueId))
    ..invalidate(pickemSeasonsProvider(leagueId))
    ..invalidate(tradeSeasonsProvider(leagueId))
    ..invalidate(whatIfSeasonsProvider(leagueId))
    ..invalidate(awardableSeasonsProvider);
  if (seasonId != null) {
    ref
      ..invalidate(seasonProvider(seasonId))
      ..invalidate(seasonParticipantsProvider(seasonId))
      ..invalidate(matchupSeasonManagersProvider(seasonId))
      ..invalidate(matchupWeeksProvider(seasonId));
  }
}
