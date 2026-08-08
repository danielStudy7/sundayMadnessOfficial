import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/data/supabase/supabase_dashboard_repository.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/dashboard/domain/repositories/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return SupabaseDashboardRepository();
});

/// Ausgewählte Saison pro Liga; `null` = neueste Saison.
final selectedSeasonIdProvider =
    StateProvider.family<String?, String>((ref, leagueId) => null);

final dashboardProvider =
    FutureProvider.family<LeagueDashboard, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  final seasonId = ref.watch(selectedSeasonIdProvider(leagueId));
  return ref.watch(dashboardRepositoryProvider).fetchDashboard(
        leagueId,
        seasonId: seasonId,
      );
});
