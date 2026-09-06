import 'package:sunday_madness_official/features/what_if/data/mappers/what_if_exception_mapper.dart';
import 'package:sunday_madness_official/features/what_if/data/mappers/what_if_mappers.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/domain/failures/what_if_failure.dart';
import 'package:sunday_madness_official/features/what_if/domain/repositories/what_if_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Liest Was-wäre-wenn-Views und Season-/Manager-Stammdaten.
class SupabaseWhatIfRepository implements WhatIfRepository {
  SupabaseWhatIfRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<List<WhatIfSeasonOption>> fetchSeasons(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('seasons')
          .select('id, year, is_complete')
          .eq('league_id', leagueId)
          .order('year', ascending: false);
      return [
        for (final row in _mapRows(rows)) WhatIfMappers.season(row),
      ];
    });
  }

  @override
  Future<List<WhatIfManager>> fetchManagers(String seasonId) {
    return _guard(() async {
      final entryRows = await _client
          .from('season_entries')
          .select('manager_id')
          .eq('season_id', seasonId);
      final ids = <String>{
        for (final row in _mapRows(entryRows))
          if (row['manager_id'] is String) row['manager_id'] as String,
      };
      if (ids.isEmpty) {
        return const [];
      }
      final rows = await _client
          .from('managers')
          .select('id, display_name')
          .inFilter('id', ids.toList(growable: false))
          .order('display_name');
      return [
        for (final row in _mapRows(rows)) WhatIfMappers.manager(row),
      ];
    });
  }

  @override
  Future<bool> hasFinalMatchups(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('matchups')
          .select('id')
          .eq('season_id', seasonId)
          .eq('is_final', true)
          .eq('is_playoff', false)
          .eq('is_consolation', false)
          .limit(1);
      return _mapRows(rows).isNotEmpty;
    });
  }

  @override
  Future<WhatIfSummary?> fetchSummary({
    required String seasonId,
    required String managerId,
  }) {
    return _guard(() async {
      final row = await _client
          .from('v_what_if_summary')
          .select()
          .eq('season_id', seasonId)
          .eq('manager_id', managerId)
          .maybeSingle();
      if (row == null) {
        return null;
      }
      return WhatIfMappers.summary(Map<String, dynamic>.from(row));
    });
  }

  @override
  Future<List<WhatIfScheduleRow>> fetchScheduleMatrix({
    required String seasonId,
    required String managerId,
  }) {
    return _guard(() async {
      final summary = await fetchSummary(
        seasonId: seasonId,
        managerId: managerId,
      );
      if (summary == null) {
        return const [];
      }

      final rows = await _client
          .from('v_what_if_schedule')
          .select()
          .eq('season_id', seasonId)
          .eq('manager_id', managerId)
          .order('wins', ascending: false);

      final scheduleIds = <String>{
        for (final row in _mapRows(rows))
          if (row['schedule_of'] is String) row['schedule_of'] as String,
        managerId,
      };
      final names = await _managerNames(scheduleIds);
      final managerName = names[managerId] ?? 'Unbekannt';

      final matrix = <WhatIfScheduleRow>[
        WhatIfMappers.actualRow(summary: summary, managerName: managerName),
        for (final row in _mapRows(rows))
          WhatIfMappers.scheduleRow(
            row: row,
            scheduleOfName:
                names[row['schedule_of'] as String?] ?? 'Unbekannt',
          ),
      ];
      return matrix;
    });
  }

  Future<Map<String, String>> _managerNames(Set<String> ids) async {
    if (ids.isEmpty) {
      return const {};
    }
    final rows = await _client
        .from('managers')
        .select('id, display_name')
        .inFilter('id', ids.toList(growable: false));
    return {
      for (final row in _mapRows(rows))
        row['id'] as String: (row['display_name'] as String?) ?? 'Unbekannt',
    };
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on WhatIfFailure {
      rethrow;
    } catch (error) {
      throw WhatIfExceptionMapper.map(error);
    }
  }

  List<Map<String, dynamic>> _mapRows(dynamic rows) {
    if (rows is! List) {
      return const [];
    }
    return [
      for (final row in rows)
        if (row is Map<String, dynamic>)
          row
        else if (row is Map)
          Map<String, dynamic>.from(row),
    ];
  }
}
