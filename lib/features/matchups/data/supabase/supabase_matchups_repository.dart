import 'dart:math';

import 'package:sunday_madness_official/features/matchups/data/mappers/matchup_exception_mapper.dart';
import 'package:sunday_madness_official/features/matchups/data/mappers/matchup_mappers.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/cast_matchup_pick_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/create_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/finalize_matchup_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pair_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/update_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:sunday_madness_official/features/matchups/domain/repositories/matchups_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// CRUD für Spieltage, Matchups und Pick'em.
class SupabaseMatchupsRepository implements MatchupsRepository {
  SupabaseMatchupsRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const _matchupSelect =
      'id, season_id, week, is_playoff, is_consolation, is_final, '
      'home_manager_id, away_manager_id, home_points, away_points, '
      'home_manager:managers!home_manager_id(id, display_name), '
      'away_manager:managers!away_manager_id(id, display_name), '
      'seasons(league_id)';

  @override
  Future<List<MatchupSeasonOption>> fetchSeasons(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('seasons')
          .select('id, year, is_complete')
          .eq('league_id', leagueId)
          .order('year', ascending: false);
      return [
        for (final row in _mapRows(rows)) MatchupMappers.season(row),
      ];
    });
  }

  @override
  Future<List<int>> fetchWeeks(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('matchups')
          .select('week')
          .eq('season_id', seasonId)
          .order('week');
      final weeks = <int>{};
      for (final row in _mapRows(rows)) {
        weeks.add(MatchupMappers.asInt(row['week']));
      }
      final sorted = weeks.toList()..sort();
      return sorted;
    });
  }

  @override
  Future<List<SpieltagMatchup>> fetchMatchupsForWeek({
    required String seasonId,
    required int week,
  }) {
    return _guard(() async {
      final rows = await _client
          .from('matchups')
          .select(_matchupSelect)
          .eq('season_id', seasonId)
          .eq('week', week)
          .order('home_manager_id');
      return [
        for (final row in _mapRows(rows)) MatchupMappers.matchup(row),
      ];
    });
  }

  @override
  Future<SpieltagMatchup> fetchMatchup(String matchupId) {
    return _guard(() async {
      final row = await _client
          .from('matchups')
          .select(_matchupSelect)
          .eq('id', matchupId)
          .maybeSingle();
      if (row == null) {
        throw const MatchupNotFoundFailure();
      }
      return MatchupMappers.matchup(Map<String, dynamic>.from(row));
    });
  }

  @override
  Future<List<MatchupManagerOption>> fetchSeasonManagers(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('season_entries')
          .select('manager_id, managers(id, display_name)')
          .eq('season_id', seasonId);

      final managers = <MatchupManagerOption>[];
      final seen = <String>{};
      for (final row in _mapRows(rows)) {
        final option = MatchupMappers.manager(row);
        if (!seen.add(option.id)) {
          continue;
        }
        managers.add(option);
      }
      managers.sort(
        (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
      );
      return managers;
    });
  }

  @override
  Future<void> createSpieltag(CreateSpieltagInput input) {
    return _guard(() async {
      _validatePairs(input.week, input.pairs);

      final existing = await _client
          .from('matchups')
          .select('id')
          .eq('season_id', input.seasonId)
          .eq('week', input.week)
          .limit(1);
      if (_mapRows(existing).isNotEmpty) {
        throw const MatchupValidationFailure();
      }

      final rows = [
        for (final pair in input.pairs)
          {
            'id': _newUuid(),
            'season_id': input.seasonId,
            'week': input.week,
            'is_playoff': input.isPlayoff,
            'is_consolation': input.isConsolation,
            'is_final': false,
            'home_manager_id': pair.homeManagerId,
            'away_manager_id': pair.awayManagerId,
            'home_points': 0,
            'away_points': 0,
          },
      ];

      await _client.from('matchups').insert(rows);
    });
  }

  @override
  Future<void> updateSpieltag(UpdateSpieltagInput input) {
    return _guard(() async {
      _validatePairs(input.week, input.pairs);

      final existingRows = await _client
          .from('matchups')
          .select(
            'id, home_manager_id, away_manager_id, is_playoff, is_consolation',
          )
          .eq('season_id', input.seasonId)
          .eq('week', input.week);
      final existing = _mapRows(existingRows);
      if (existing.isEmpty) {
        throw const MatchupNotFoundFailure();
      }

      String pairKey(String home, String away) => '$home|$away';

      final desiredKeys = {
        for (final pair in input.pairs)
          pairKey(pair.homeManagerId, pair.awayManagerId),
      };

      final keepIds = <String>{};
      final toDelete = <String>[];

      for (final row in existing) {
        final id = row['id'] as String;
        final key = pairKey(
          row['home_manager_id'] as String,
          row['away_manager_id'] as String,
        );
        if (desiredKeys.contains(key)) {
          keepIds.add(id);
        } else {
          toDelete.add(id);
        }
      }

      if (toDelete.isNotEmpty) {
        await _client.from('matchups').delete().inFilter('id', toDelete);
      }

      if (keepIds.isNotEmpty) {
        await _client.from('matchups').update({
          'is_playoff': input.isPlayoff,
          'is_consolation': input.isConsolation,
        }).inFilter('id', keepIds.toList(growable: false));
      }

      final existingKeys = {
        for (final row in existing)
          if (keepIds.contains(row['id'] as String))
            pairKey(
              row['home_manager_id'] as String,
              row['away_manager_id'] as String,
            ),
      };

      final toInsert = [
        for (final pair in input.pairs)
          if (!existingKeys
              .contains(pairKey(pair.homeManagerId, pair.awayManagerId)))
            {
              'id': _newUuid(),
              'season_id': input.seasonId,
              'week': input.week,
              'is_playoff': input.isPlayoff,
              'is_consolation': input.isConsolation,
              'is_final': false,
              'home_manager_id': pair.homeManagerId,
              'away_manager_id': pair.awayManagerId,
              'home_points': 0,
              'away_points': 0,
            },
      ];

      if (toInsert.isNotEmpty) {
        await _client.from('matchups').insert(toInsert);
      }
    });
  }

  @override
  Future<void> finalizeMatchup(FinalizeMatchupInput input) {
    return _guard(() async {
      if (input.homePoints < 0 || input.awayPoints < 0) {
        throw const MatchupValidationFailure();
      }

      final updated = await _client
          .from('matchups')
          .update({
            'home_points': input.homePoints,
            'away_points': input.awayPoints,
            'is_final': true,
          })
          .eq('id', input.matchupId)
          .select('id');

      if (_mapRows(updated).isEmpty) {
        throw const MatchupPermissionFailure();
      }
    });
  }

  @override
  Future<void> deleteMatchup(String matchupId) {
    return _guard(() async {
      final deleted = await _client
          .from('matchups')
          .delete()
          .eq('id', matchupId)
          .select('id');
      if (_mapRows(deleted).isEmpty) {
        throw const MatchupPermissionFailure();
      }
    });
  }

  @override
  Future<void> deleteSpieltag({
    required String seasonId,
    required int week,
  }) {
    return _guard(() async {
      final deleted = await _client
          .from('matchups')
          .delete()
          .eq('season_id', seasonId)
          .eq('week', week)
          .select('id');
      if (_mapRows(deleted).isEmpty) {
        throw const MatchupNotFoundFailure();
      }
      await _client
          .from('season_weeks')
          .delete()
          .eq('season_id', seasonId)
          .eq('week', week);
    });
  }

  @override
  Future<MatchupPickSummary> fetchPickSummary({
    required String matchupId,
    required String homeManagerId,
    required String awayManagerId,
    String? currentManagerId,
  }) {
    return _guard(() async {
      final rows = await _client
          .from('pickem_picks')
          .select('manager_id, predicted_winner_id')
          .eq('matchup_id', matchupId);
      return MatchupMappers.pickSummary(
        pickRows: _mapRows(rows),
        homeManagerId: homeManagerId,
        awayManagerId: awayManagerId,
        currentManagerId: currentManagerId,
      );
    });
  }

  @override
  Future<void> castPick(CastMatchupPickInput input) {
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

  @override
  Future<MatchupRivalrySnapshot?> fetchRivalrySnapshot({
    required String matchupId,
    required String leagueId,
    required String homeManagerId,
    required String awayManagerId,
  }) {
    return _guard(() async {
      final bannerRows = await _client
          .from('v_rivalry_banner')
          .select()
          .eq('matchup_id', matchupId)
          .eq('league_id', leagueId)
          .eq('manager_id', homeManagerId)
          .limit(1);
      final banners = _mapRows(bannerRows);
      if (banners.isNotEmpty) {
        return MatchupMappers.rivalryFromBanner(banners.first);
      }

      // leagueId scoped the rivalry banner above; H2H-View ist global.
      final h2hRows = await _client
          .from('v_head_to_head')
          .select(
            'manager_id, opponent_id, games, wins, losses, ties, avg_pf, avg_pa',
          )
          .eq('manager_id', homeManagerId)
          .eq('opponent_id', awayManagerId)
          .limit(1);
      final h2h = _mapRows(h2hRows);
      if (h2h.isEmpty) {
        return null;
      }
      return MatchupMappers.rivalryFromH2h(h2h.first);
    });
  }

  void _validatePairs(int week, List<MatchupPairInput> pairs) {
    if (week <= 0 || pairs.isEmpty) {
      throw const MatchupValidationFailure();
    }

    final seen = <String>{};
    for (final pair in pairs) {
      if (pair.homeManagerId == pair.awayManagerId) {
        throw const MatchupValidationFailure();
      }
      if (!seen.add(pair.homeManagerId) || !seen.add(pair.awayManagerId)) {
        throw const MatchupValidationFailure();
      }
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on MatchupFailure {
      rethrow;
    } catch (error) {
      throw MatchupExceptionMapper.map(error);
    }
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) =>
      rows.map((row) => Map<String, dynamic>.from(row as Map)).toList(
            growable: false,
          );

  String _newUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}
