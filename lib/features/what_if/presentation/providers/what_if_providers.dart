import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/what_if/data/supabase/supabase_what_if_repository.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/domain/repositories/what_if_repository.dart';

final whatIfRepositoryProvider = Provider<WhatIfRepository>((ref) {
  return SupabaseWhatIfRepository();
});

final whatIfSeasonsProvider =
    FutureProvider.family<List<WhatIfSeasonOption>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(whatIfRepositoryProvider).fetchSeasons(leagueId);
});

/// Effektive Saison-ID: Auswahl aus [selectedSeasonIdProvider] oder neueste.
final effectiveWhatIfSeasonIdProvider =
    Provider.family<AsyncValue<String?>, String>((ref, leagueId) {
  final seasonsAsync = ref.watch(whatIfSeasonsProvider(leagueId));
  final selected = ref.watch(selectedSeasonIdProvider(leagueId));

  return seasonsAsync.whenData((seasons) {
    if (seasons.isEmpty) {
      return null;
    }
    if (selected != null) {
      for (final season in seasons) {
        if (season.id == selected) {
          return selected;
        }
      }
    }
    return seasons.first.id;
  });
});

final whatIfManagersProvider =
    FutureProvider.family<List<WhatIfManager>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(whatIfRepositoryProvider).fetchManagers(seasonId);
});

/// Ausgewählter Manager je Liga.
final selectedWhatIfManagerIdProvider =
    StateProvider.family<String?, String>((ref, leagueId) => null);

final whatIfHasFinalMatchupsProvider =
    FutureProvider.family<bool, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(whatIfRepositoryProvider).hasFinalMatchups(seasonId);
});

typedef WhatIfQuery = ({String seasonId, String managerId});

final whatIfSummaryProvider =
    FutureProvider.family<WhatIfSummary?, WhatIfQuery>((ref, query) {
  ref.watch(currentUserProvider);
  return ref.watch(whatIfRepositoryProvider).fetchSummary(
        seasonId: query.seasonId,
        managerId: query.managerId,
      );
});

final whatIfScheduleProvider =
    FutureProvider.family<List<WhatIfScheduleRow>, WhatIfQuery>((ref, query) {
  ref.watch(currentUserProvider);
  return ref.watch(whatIfRepositoryProvider).fetchScheduleMatrix(
        seasonId: query.seasonId,
        managerId: query.managerId,
      );
});

enum WhatIfSortMode { winsDesc, nameAsc, winPctDesc }

final whatIfSortModeProvider =
    StateProvider.family<WhatIfSortMode, String>((ref, leagueId) {
  return WhatIfSortMode.winsDesc;
});
