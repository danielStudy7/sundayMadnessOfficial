import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/matchups/data/supabase/supabase_matchups_repository.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/repositories/matchups_repository.dart';

final matchupsRepositoryProvider = Provider<MatchupsRepository>((ref) {
  return SupabaseMatchupsRepository();
});

final matchupSeasonsProvider =
    FutureProvider.family<List<MatchupSeasonOption>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchSeasons(leagueId);
});

/// Effektive Saison-ID: Auswahl aus [selectedSeasonIdProvider] oder neueste.
final effectiveMatchupSeasonIdProvider =
    Provider.family<AsyncValue<String?>, String>((ref, leagueId) {
  final seasonsAsync = ref.watch(matchupSeasonsProvider(leagueId));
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

final matchupWeeksProvider =
    FutureProvider.family<List<int>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchWeeks(seasonId);
});

/// Ausgewählte Woche je Liga (null = erste vorhandene / Create-Default).
final selectedMatchupWeekProvider =
    StateProvider.family<int?, String>((ref, leagueId) => null);

/// Effektive Woche: Auswahl, sonst erste vorhandene Woche, sonst 1.
final effectiveMatchupWeekProvider =
    Provider.family<AsyncValue<int>, String>((ref, leagueId) {
  final seasonAsync = ref.watch(effectiveMatchupSeasonIdProvider(leagueId));
  final selectedWeek = ref.watch(selectedMatchupWeekProvider(leagueId));

  return seasonAsync.when(
    data: (seasonId) {
      if (seasonId == null) {
        return const AsyncData(1);
      }
      final weeksAsync = ref.watch(matchupWeeksProvider(seasonId));
      return weeksAsync.when(
        data: (weeks) {
          if (selectedWeek != null) {
            return AsyncData(selectedWeek);
          }
          if (weeks.isNotEmpty) {
            return AsyncData(weeks.first);
          }
          return const AsyncData(1);
        },
        loading: () => const AsyncLoading(),
        error: AsyncError.new,
      );
    },
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
  );
});

typedef SpieltagQuery = ({String seasonId, int week});

final spieltagMatchupsProvider =
    FutureProvider.family<List<SpieltagMatchup>, SpieltagQuery>((ref, query) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchMatchupsForWeek(
        seasonId: query.seasonId,
        week: query.week,
      );
});

final matchupDetailProvider =
    FutureProvider.autoDispose.family<SpieltagMatchup, String>((ref, matchupId) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchMatchup(matchupId);
});

final matchupSeasonManagersProvider =
    FutureProvider.family<List<MatchupManagerOption>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchSeasonManagers(seasonId);
});

typedef MatchupPickQuery = ({
  String matchupId,
  String homeManagerId,
  String awayManagerId,
});

final matchupPickSummaryProvider =
    FutureProvider.autoDispose.family<MatchupPickSummary, MatchupPickQuery>(
  (ref, query) async {
    ref.watch(currentUserProvider);
    final managerId = await ref.watch(currentManagerIdProvider.future);
    return ref.watch(matchupsRepositoryProvider).fetchPickSummary(
          matchupId: query.matchupId,
          homeManagerId: query.homeManagerId,
          awayManagerId: query.awayManagerId,
          currentManagerId: managerId,
        );
  },
);

typedef MatchupRivalryQuery = ({
  String matchupId,
  String leagueId,
  String homeManagerId,
  String awayManagerId,
});

final matchupRivalryProvider = FutureProvider.autoDispose
    .family<MatchupRivalrySnapshot?, MatchupRivalryQuery>((ref, query) {
  ref.watch(currentUserProvider);
  return ref.watch(matchupsRepositoryProvider).fetchRivalrySnapshot(
        matchupId: query.matchupId,
        leagueId: query.leagueId,
        homeManagerId: query.homeManagerId,
        awayManagerId: query.awayManagerId,
      );
});
