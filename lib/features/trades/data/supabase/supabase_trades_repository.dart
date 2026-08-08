import 'dart:math';

import 'package:sunday_madness_official/features/trades/data/mappers/trade_exception_mapper.dart';
import 'package:sunday_madness_official/features/trades/data/mappers/trade_mappers.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/create_trade_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/nfl_player.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_points_update.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_manager_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_season_option.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/domain/repositories/trades_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Lädt Trade-Historie und legt Trades inkl. Items / NFL-Spieler an.
class SupabaseTradesRepository implements TradesRepository {
  SupabaseTradesRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<List<TradeSeasonOption>> fetchSeasons(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('seasons')
          .select('id, year, is_complete')
          .eq('league_id', leagueId)
          .order('year', ascending: false);
      return [
        for (final row in _mapRows(rows)) TradeMappers.season(row),
      ];
    });
  }

  @override
  Future<List<SeasonTrade>> fetchSeasonTrades(String seasonId) {
    return _guard(() async {
      final tradeRows = await _client
          .from('trades')
          .select('id, season_id, week, executed_at, note, created_at')
          .eq('season_id', seasonId)
          .order('executed_at', ascending: false)
          .order('created_at', ascending: false);

      final trades = _mapRows(tradeRows);
      if (trades.isEmpty) {
        return const [];
      }

      final tradeIds = [for (final row in trades) row['id'] as String];

      final results = await (
        _client
            .from('trade_items')
            .select(
              'id, trade_id, from_manager_id, to_manager_id, player_id, '
              'points_after, nfl_players(name)',
            )
            .inFilter('trade_id', tradeIds),
        _client
            .from('v_trade_evaluation')
            .select(
              'trade_id, season_id, week, manager_id, display_name, '
              'players_received, points_received',
            )
            .eq('season_id', seasonId),
      ).wait;

      return TradeMappers.seasonTrades(
        tradeRows: trades,
        itemRows: _mapRows(results.$1),
        evaluationRows: _mapRows(results.$2),
      );
    });
  }

  @override
  Future<List<TradeManagerOption>> fetchSeasonManagers(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('season_entries')
          .select('manager_id, managers(id, display_name)')
          .eq('season_id', seasonId);

      final managers = <TradeManagerOption>[];
      final seen = <String>{};
      for (final row in _mapRows(rows)) {
        final embedded = row['managers'];
        final map =
            embedded is Map ? Map<String, dynamic>.from(embedded) : null;
        final id = (map?['id'] as String?) ?? row['manager_id'] as String?;
        if (id == null || !seen.add(id)) {
          continue;
        }
        managers.add(
          TradeManagerOption(
            id: id,
            displayName: (map?['display_name'] as String?) ?? 'Unbekannt',
          ),
        );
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
  Future<List<NflPlayer>> searchPlayers(String query) {
    return _guard(() async {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        return const [];
      }

      final rows = await _client
          .from('nfl_players')
          .select('id, name, position, nfl_team')
          .ilike('name', '%$trimmed%')
          .order('name')
          .limit(20);

      return [for (final row in _mapRows(rows)) TradeMappers.player(row)];
    });
  }

  @override
  Future<void> createTrade(CreateTradeInput input) {
    return _guard(() async {
      if (input.items.isEmpty) {
        throw const TradeValidationFailure();
      }
      for (final item in input.items) {
        if (item.fromManagerId == item.toManagerId ||
            item.playerName.trim().isEmpty) {
          throw const TradeValidationFailure();
        }
      }

      // Client-seitige ID: vermeidet Insert+.select()-Probleme, wenn die
      // RETURNING-Zeile unter RLS nicht zurückkommt.
      final tradeId = _newUuid();
      await _client.from('trades').insert({
        'id': tradeId,
        'season_id': input.seasonId,
        if (input.week != null) 'week': input.week,
        if (input.executedAt != null)
          'executed_at': _dateOnly(input.executedAt!),
        if (input.note != null && input.note!.trim().isNotEmpty)
          'note': input.note!.trim(),
      });

      final itemPayloads = <Map<String, dynamic>>[];
      for (final item in input.items) {
        final playerId = await _findOrCreatePlayer(
          name: item.playerName.trim(),
          position: item.position?.trim(),
          nflTeam: item.nflTeam?.trim(),
        );
        itemPayloads.add({
          'trade_id': tradeId,
          'from_manager_id': item.fromManagerId,
          'to_manager_id': item.toManagerId,
          'player_id': playerId,
          if (item.pointsAfter != null) 'points_after': item.pointsAfter,
        });
      }

      await _client.from('trade_items').insert(itemPayloads);
    });
  }

  @override
  Future<void> updateTradeItemPoints(List<TradeItemPointsUpdate> updates) {
    return _guard(() async {
      if (updates.isEmpty) {
        return;
      }

      for (final update in updates) {
        if (update.itemId.isEmpty) {
          throw const TradeValidationFailure();
        }
        final updated = await _client
            .from('trade_items')
            .update({'points_after': update.pointsAfter})
            .eq('id', update.itemId)
            .select('id');
        if (_mapRows(updated).isEmpty) {
          throw const TradePermissionFailure();
        }
      }
    });
  }

  @override
  Future<void> deleteTrade(String tradeId) {
    return _guard(() async {
      if (tradeId.isEmpty) {
        throw const TradeValidationFailure();
      }
      final deleted = await _client
          .from('trades')
          .delete()
          .eq('id', tradeId)
          .select('id');
      if (_mapRows(deleted).isEmpty) {
        throw const TradePermissionFailure();
      }
    });
  }

  Future<String> _findOrCreatePlayer({
    required String name,
    String? position,
    String? nflTeam,
  }) async {
    // Kein maybeSingle: 0 Treffer liefern sonst leicht PGRST116.
    final existingRows = await _client
        .from('nfl_players')
        .select('id')
        .ilike('name', name)
        .limit(1);
    final existing = _mapRows(existingRows);
    if (existing.isNotEmpty) {
      return existing.first['id'] as String;
    }

    final createdRows = await _client
        .from('nfl_players')
        .insert({
          'name': name,
          if (position != null && position.isNotEmpty) 'position': position,
          if (nflTeam != null && nflTeam.isNotEmpty) 'nfl_team': nflTeam,
        })
        .select('id');
    final created = _mapRows(createdRows);
    if (created.isEmpty) {
      throw const TradePermissionFailure();
    }
    return created.first['id'] as String;
  }

  /// RFC-4122 Version-4 UUID ohne Extra-Dependency.
  static String _newUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  static String _dateOnly(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TradeFailure {
      rethrow;
    } catch (error) {
      throw TradeExceptionMapper.map(error);
    }
  }
}
