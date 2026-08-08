import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/stats/data/supabase/supabase_stats_repository.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';
import 'package:sunday_madness_official/features/stats/domain/repositories/stats_repository.dart';

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return SupabaseStatsRepository();
});

final leagueStatsProvider =
    FutureProvider.family<LeagueStats, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(statsRepositoryProvider).fetchLeagueStats(leagueId);
});
