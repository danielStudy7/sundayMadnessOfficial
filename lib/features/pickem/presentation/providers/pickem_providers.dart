import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/pickem/data/supabase/supabase_pickem_repository.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/repositories/pickem_repository.dart';

final pickemRepositoryProvider = Provider<PickemRepository>((ref) {
  return SupabasePickemRepository();
});

final pickemSeasonsProvider =
    FutureProvider.family<List<PickemSeasonOption>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(pickemRepositoryProvider).fetchSeasons(leagueId);
});

/// Effektive Saison-ID: Auswahl aus [selectedSeasonIdProvider] oder neueste.
final effectivePickemSeasonIdProvider =
    Provider.family<AsyncValue<String?>, String>((ref, leagueId) {
  final seasonsAsync = ref.watch(pickemSeasonsProvider(leagueId));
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

final pickemLeagueSettingsProvider =
    FutureProvider.family<PickemLeagueSettings, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(pickemRepositoryProvider).fetchLeagueSettings(leagueId);
});

final pickemWeeksProvider =
    FutureProvider.family<List<PickemWeekConfig>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(pickemRepositoryProvider).fetchWeeks(seasonId);
});

/// Ausgewählter Spieltag je Liga (null = erste vorhandene Woche).
final selectedPickemWeekProvider =
    StateProvider.family<int?, String>((ref, leagueId) => null);

/// Effektive Woche: Auswahl oder erste vorhandene Woche.
final effectivePickemWeekProvider =
    Provider.family<AsyncValue<int?>, String>((ref, leagueId) {
  final seasonAsync = ref.watch(effectivePickemSeasonIdProvider(leagueId));
  final selectedWeek = ref.watch(selectedPickemWeekProvider(leagueId));

  return seasonAsync.when(
    data: (seasonId) {
      if (seasonId == null) {
        return const AsyncData(null);
      }
      final weeksAsync = ref.watch(pickemWeeksProvider(seasonId));
      return weeksAsync.when(
        data: (weeks) {
          if (weeks.isEmpty) {
            return const AsyncData(null);
          }
          if (selectedWeek != null) {
            for (final week in weeks) {
              if (week.week == selectedWeek) {
                return AsyncData(selectedWeek);
              }
            }
          }
          // Bevorzuge ersten noch tippbaren Spieltag.
          for (final week in weeks) {
            if (!week.picksLocked) {
              return AsyncData(week.week);
            }
          }
          return AsyncData(weeks.first.week);
        },
        loading: () => const AsyncLoading(),
        error: AsyncError.new,
      );
    },
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
  );
});

typedef PickemWeekQuery = ({String seasonId, int week});

final pickemWeekMatchupsProvider =
    FutureProvider.family<List<PickemOpenMatchup>, PickemWeekQuery>(
  (ref, query) {
    ref.watch(currentUserProvider);
    return ref.watch(pickemRepositoryProvider).fetchWeekMatchups(
          seasonId: query.seasonId,
          week: query.week,
        );
  },
);

final pickemStandingsProvider =
    FutureProvider.family<List<PickemStanding>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(pickemRepositoryProvider).fetchStandings(seasonId);
});

final pickemMyResultsProvider =
    FutureProvider.family<List<PickemResultRow>, String>((ref, seasonId) async {
  ref.watch(currentUserProvider);
  final managerId = await ref.watch(currentManagerIdProvider.future);
  if (managerId == null) {
    return const [];
  }
  return ref.watch(pickemRepositoryProvider).fetchResults(
        seasonId: seasonId,
        managerId: managerId,
      );
});
