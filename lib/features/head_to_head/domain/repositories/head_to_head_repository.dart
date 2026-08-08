import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';

/// Alle Methoden werfen bei Fehlern eine [HeadToHeadFailure].
abstract interface class HeadToHeadRepository {
  /// Manager mit `season_entries` in der Liga (historisch inkl. Ausgetretene).
  Future<List<HeadToHeadManager>> fetchLeagueManagers(String leagueId);

  /// Bilanz A vs B aus `v_head_to_head`, oder `null` wenn keine Matchups.
  Future<HeadToHeadRecord?> fetchHeadToHead({
    required String leagueId,
    required String managerId,
    required String opponentId,
  });
}
