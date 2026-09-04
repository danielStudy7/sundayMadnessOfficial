import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/head_to_head/data/mappers/head_to_head_exception_mapper.dart';
import 'package:sunday_madness_official/features/head_to_head/data/mappers/head_to_head_mappers.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/failures/head_to_head_failure.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/repositories/head_to_head_repository.dart';

/// Lädt Manager und Bilanz aus `v_league_head_to_head`.
///
/// Die View aggregiert je Liga, damit gemeinsame Duelle aus anderen Ligen
/// die Bilanz nicht aufblähen.
class SupabaseHeadToHeadRepository implements HeadToHeadRepository {
  SupabaseHeadToHeadRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<List<HeadToHeadManager>> fetchLeagueManagers(String leagueId) {
    return _guard(() async {
      final managerIds = await _leagueManagerIds(leagueId);
      if (managerIds.isEmpty) {
        return const [];
      }
      final rows = await _client
          .from('managers')
          .select('id, display_name')
          .inFilter('id', managerIds.toList(growable: false));
      return HeadToHeadMappers.managers(_mapRows(rows));
    });
  }

  @override
  Future<HeadToHeadRecord?> fetchHeadToHead({
    required String leagueId,
    required String managerId,
    required String opponentId,
  }) {
    return _guard(() async {
      if (managerId == opponentId) {
        return null;
      }

      final managerIds = await _leagueManagerIds(leagueId);
      if (!managerIds.contains(managerId) ||
          !managerIds.contains(opponentId)) {
        throw const HeadToHeadNotFoundFailure();
      }

      final names = await _managerNames({managerId, opponentId});

      final results = await (
        _client
            .from('v_league_head_to_head')
            .select(
              'manager_id, opponent_id, games, wins, losses, ties, '
              'avg_pf, avg_pa, biggest_win_margin',
            )
            .eq('league_id', leagueId)
            .eq('manager_id', managerId)
            .eq('opponent_id', opponentId)
            .maybeSingle(),
        _client
            .from('v_league_head_to_head')
            .select('biggest_win_margin')
            .eq('league_id', leagueId)
            .eq('manager_id', opponentId)
            .eq('opponent_id', managerId)
            .maybeSingle(),
      ).wait;

      final forward = results.$1;
      final reverse = results.$2;
      final reverseMargin = reverse == null
          ? null
          : HeadToHeadMappers.asDoubleOrNull(reverse['biggest_win_margin']);

      return HeadToHeadMappers.record(
        forward == null ? null : Map<String, dynamic>.from(forward),
        managerId: managerId,
        opponentId: opponentId,
        managerName: names[managerId] ?? 'Unbekannt',
        opponentName: names[opponentId] ?? 'Unbekannt',
        reverseBiggestWinMargin: reverseMargin,
      );
    });
  }

  Future<Set<String>> _leagueManagerIds(String leagueId) async {
    final rows = await _client
        .from('season_entries')
        .select('manager_id, seasons!inner(league_id)')
        .eq('seasons.league_id', leagueId);
    return {
      for (final row in _mapRows(rows)) row['manager_id'] as String,
    };
  }

  Future<Map<String, String>> _managerNames(Set<String> managerIds) async {
    if (managerIds.isEmpty) {
      return const {};
    }
    final rows = await _client
        .from('managers')
        .select('id, display_name')
        .inFilter('id', managerIds.toList(growable: false));
    return {
      for (final row in _mapRows(rows))
        row['id'] as String:
            (row['display_name'] as String?) ?? 'Unbekannt',
    };
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on HeadToHeadFailure {
      rethrow;
    } catch (error) {
      throw HeadToHeadExceptionMapper.map(error);
    }
  }
}
