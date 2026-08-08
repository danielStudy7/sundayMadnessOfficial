import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/head_to_head/data/supabase/supabase_head_to_head_repository.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/repositories/head_to_head_repository.dart';

final headToHeadRepositoryProvider = Provider<HeadToHeadRepository>((ref) {
  return SupabaseHeadToHeadRepository();
});

/// Manager mit Season-Einträgen in der Liga (Dropdown-Quellen).
final h2hManagersProvider =
    FutureProvider.family<List<HeadToHeadManager>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(headToHeadRepositoryProvider).fetchLeagueManagers(leagueId);
});

/// Ausgewählter Manager A (linke Seite / Perspektive der Bilanz).
final selectedH2hManagerAProvider =
    StateProvider.family<String?, String>((ref, leagueId) => null);

/// Ausgewählter Manager B (Gegner).
final selectedH2hManagerBProvider =
    StateProvider.family<String?, String>((ref, leagueId) => null);

/// Query-Key für die gerichtete Bilanz A → B.
typedef HeadToHeadQuery = ({
  String leagueId,
  String managerId,
  String opponentId,
});

final headToHeadRecordProvider =
    FutureProvider.family<HeadToHeadRecord?, HeadToHeadQuery>((ref, query) {
  ref.watch(currentUserProvider);
  return ref.watch(headToHeadRepositoryProvider).fetchHeadToHead(
        leagueId: query.leagueId,
        managerId: query.managerId,
        opponentId: query.opponentId,
      );
});
