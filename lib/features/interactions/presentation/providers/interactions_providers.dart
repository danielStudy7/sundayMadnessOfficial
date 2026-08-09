import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/interactions/data/supabase/supabase_interactions_repository.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';
import 'package:sunday_madness_official/features/interactions/domain/repositories/interactions_repository.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';

final interactionsRepositoryProvider = Provider<InteractionsRepository>((ref) {
  return SupabaseInteractionsRepository();
});

/// Rivalen-Banner für den eingeloggten Manager in der Liga.
final rivalryBannerProvider =
    FutureProvider.family<RivalryBannerInfo?, String>((ref, leagueId) async {
  ref.watch(currentUserProvider);
  final managerId = await ref.watch(currentManagerIdProvider.future);
  if (managerId == null) {
    return null;
  }
  return ref.watch(interactionsRepositoryProvider).fetchRivalryBanner(
        leagueId: leagueId,
        managerId: managerId,
      );
});

/// Zufälliger Fakt des Tages; per Invalidate neu würfelbar.
final dailyFactProvider =
    FutureProvider.family<DailyLeagueFact?, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref
      .watch(interactionsRepositoryProvider)
      .fetchRandomLeagueFact(leagueId);
});
