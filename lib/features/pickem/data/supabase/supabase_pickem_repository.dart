import 'package:sunday_madness_official/features/pickem/data/mappers/pickem_exception_mapper.dart';
import 'package:sunday_madness_official/features/pickem/data/mappers/pickem_mappers.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/cast_pickem_pick_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/update_pickem_league_settings_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/upsert_pickem_week_config_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:sunday_madness_official/features/pickem/domain/repositories/pickem_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Tipps, Auswertung, Fristen und Rangliste.
class SupabasePickemRepository implements PickemRepository {
  SupabasePickemRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<List<PickemSeasonOption>> fetchSeasons(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('seasons')
          .select('id, year, is_complete')
          .eq('league_id', leagueId)
          .order('year', ascending: false);
      return [
        for (final row in _mapRows(rows)) PickemMappers.season(row),
      ];
    });
  }

  @override
  Future<PickemLeagueSettings> fetchLeagueSettings(String leagueId) {
    return _guard(() async {
      final row = await _client
          .from('leagues')
          .select(
            'pickem_pick_deadline_dow, pickem_pick_deadline_time, '
            'pickem_close_dow, pickem_close_time',
          )
          .eq('id', leagueId)
          .maybeSingle();
      if (row == null) {
        throw const PickemNotFoundFailure();
      }
      return PickemMappers.leagueSettings(
        Map<String, dynamic>.from(row),
        leagueId: leagueId,
      );
    });
  }

  @override
  Future<void> updateLeagueSettings(UpdatePickemLeagueSettingsInput input) {
    return _guard(() async {
      final updated = await _client
          .from('leagues')
          .update({
            'pickem_pick_deadline_dow': input.pickDeadlineDow,
            'pickem_pick_deadline_time': PickemMappers.formatTime(
              input.pickDeadlineHour,
              input.pickDeadlineMinute,
            ),
            'pickem_close_dow': input.closeDow,
            'pickem_close_time': PickemMappers.formatTime(
              input.closeHour,
              input.closeMinute,
            ),
          })
          .eq('id', input.leagueId)
          .select('id');
      if (_mapRows(updated).isEmpty) {
        throw const PickemPermissionFailure();
      }
    });
  }

  @override
  Future<List<PickemWeekConfig>> fetchWeeks(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('v_pickem_weeks')
          .select()
          .eq('season_id', seasonId)
          .order('week');
      return [
        for (final row in _mapRows(rows)) PickemMappers.weekConfig(row),
      ];
    });
  }

  @override
  Future<void> upsertWeekConfig(UpsertPickemWeekConfigInput input) {
    return _guard(() async {
      if (input.week <= 0) {
        throw const PickemValidationFailure();
      }
      final payload = {
        'pick_deadline_at': input.pickDeadlineAt?.toUtc().toIso8601String(),
        'closes_at': input.closesAt?.toUtc().toIso8601String(),
      };
      final existing = await _client
          .from('season_weeks')
          .select('season_id')
          .eq('season_id', input.seasonId)
          .eq('week', input.week)
          .maybeSingle();
      if (existing == null) {
        await _client.from('season_weeks').insert({
          'season_id': input.seasonId,
          'week': input.week,
          ...payload,
        });
      } else {
        final updated = await _client
            .from('season_weeks')
            .update(payload)
            .eq('season_id', input.seasonId)
            .eq('week', input.week)
            .select('season_id');
        if (_mapRows(updated).isEmpty) {
          throw const PickemPermissionFailure();
        }
      }
    });
  }

  @override
  Future<void> closeSpieltag({
    required String seasonId,
    required int week,
  }) {
    return _guard(() async {
      final existing = await _client
          .from('season_weeks')
          .select('season_id')
          .eq('season_id', seasonId)
          .eq('week', week)
          .maybeSingle();

      if (existing == null) {
        await _client.from('season_weeks').insert({
          'season_id': seasonId,
          'week': week,
          'closed_at': DateTime.now().toUtc().toIso8601String(),
        });
      } else {
        final updated = await _client
            .from('season_weeks')
            .update({
              'closed_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('season_id', seasonId)
            .eq('week', week)
            .select('season_id');
        if (_mapRows(updated).isEmpty) {
          throw const PickemPermissionFailure();
        }
      }
    });
  }

  @override
  Future<List<PickemOpenMatchup>> fetchWeekMatchups({
    required String seasonId,
    required int week,
  }) {
    return _guard(() async {
      final rows = await _client
          .from('v_pickem_week_matchups')
          .select()
          .eq('season_id', seasonId)
          .eq('week', week)
          .order('home_manager_id');
      return [
        for (final row in _mapRows(rows)) PickemMappers.openMatchup(row),
      ];
    });
  }

  @override
  Future<List<PickemOpenMatchup>> fetchOpenMatchups({
    required String leagueId,
    String? seasonId,
  }) {
    return _guard(() async {
      var query = _client
          .from('v_open_matchups')
          .select()
          .eq('league_id', leagueId);
      if (seasonId != null) {
        query = query.eq('season_id', seasonId);
      }
      final rows = await query.order('week').order('home_manager_id');
      return [
        for (final row in _mapRows(rows)) PickemMappers.openMatchup(row),
      ];
    });
  }

  @override
  Future<List<PickemStanding>> fetchStandings(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('v_pickem_standings')
          .select()
          .eq('season_id', seasonId);
      final standings = [
        for (final row in _mapRows(rows)) PickemMappers.standing(row),
      ];
      standings.sort((a, b) {
        final aPct = a.accuracyPct ?? -1;
        final bPct = b.accuracyPct ?? -1;
        final byPct = bPct.compareTo(aPct);
        if (byPct != 0) {
          return byPct;
        }
        final byCorrect = b.correct.compareTo(a.correct);
        if (byCorrect != 0) {
          return byCorrect;
        }
        return a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            );
      });
      return standings;
    });
  }

  @override
  Future<List<PickemResultRow>> fetchResults({
    required String seasonId,
    required String managerId,
  }) {
    return _guard(() async {
      final rows = await _client
          .from('v_pickem_results')
          .select()
          .eq('season_id', seasonId)
          .eq('manager_id', managerId)
          .order('week')
          .order('matchup_id');
      final resultRows = _mapRows(rows);
      if (resultRows.isEmpty) {
        return const [];
      }

      final matchupIds = <String>{
        for (final row in resultRows) row['matchup_id'] as String,
      };
      final predictedIds = <String>{
        for (final row in resultRows) row['predicted_winner_id'] as String,
      };
      final actualIds = <String>{
        for (final row in resultRows)
          if (row['actual_winner_id'] != null) row['actual_winner_id'] as String,
      };

      final matchupMeta = await _matchupSides(matchupIds);
      for (final sides in matchupMeta.values) {
        predictedIds.add(sides.homeId);
        predictedIds.add(sides.awayId);
      }

      final names = await _managerNames({...predictedIds, ...actualIds});

      return [
        for (final row in resultRows)
          PickemMappers.result(
            row: row,
            managerNames: names,
            matchups: matchupMeta,
          ),
      ];
    });
  }

  @override
  Future<void> castPick(CastPickemPickInput input) {
    return _guard(() async {
      await _client.from('pickem_picks').upsert(
        {
          'matchup_id': input.matchupId,
          'manager_id': input.managerId,
          'predicted_winner_id': input.predictedWinnerId,
        },
        onConflict: 'matchup_id,manager_id',
      );
    });
  }

  Future<Map<String, ({String homeId, String homeName, String awayId, String awayName})>>
      _matchupSides(Set<String> matchupIds) async {
    if (matchupIds.isEmpty) {
      return {};
    }
    final rows = await _client
        .from('matchups')
        .select(
          'id, home_manager_id, away_manager_id, '
          'home_manager:managers!home_manager_id(id, display_name), '
          'away_manager:managers!away_manager_id(id, display_name)',
        )
        .inFilter('id', matchupIds.toList(growable: false));

    final result =
        <String, ({String homeId, String homeName, String awayId, String awayName})>{};
    for (final row in _mapRows(rows)) {
      final id = row['id'] as String?;
      if (id == null) {
        continue;
      }
      final home = row['home_manager'];
      final away = row['away_manager'];
      final homeMap = home is Map ? Map<String, dynamic>.from(home) : null;
      final awayMap = away is Map ? Map<String, dynamic>.from(away) : null;
      result[id] = (
        homeId: (row['home_manager_id'] as String?) ?? '',
        homeName: (homeMap?['display_name'] as String?) ?? 'Unbekannt',
        awayId: (row['away_manager_id'] as String?) ?? '',
        awayName: (awayMap?['display_name'] as String?) ?? 'Unbekannt',
      );
    }
    return result;
  }

  Future<Map<String, String>> _managerNames(Set<String> ids) async {
    if (ids.isEmpty) {
      return {};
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
    } on PickemFailure {
      rethrow;
    } catch (error) {
      throw PickemExceptionMapper.map(error);
    }
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) =>
      rows.map((row) => Map<String, dynamic>.from(row as Map)).toList(
            growable: false,
          );
}
