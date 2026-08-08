import 'package:sunday_madness_official/features/trades/data/mappers/trade_exception_mapper.dart';
import 'package:sunday_madness_official/features/trades/data/mappers/trade_tribunal_mappers.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/cast_trade_vote_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/domain/repositories/trade_tribunal_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Tribunal-Daten aus Views + Upsert in `trade_votes`.
class SupabaseTradeTribunalRepository implements TradeTribunalRepository {
  SupabaseTradeTribunalRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<TradeTribunal> fetchTribunal(String tradeId) {
    return _guard(() async {
      if (tradeId.isEmpty) {
        throw const TradeValidationFailure();
      }

      final tradeRow = await _client
          .from('trades')
          .select('id, season_id, week, executed_at, note')
          .eq('id', tradeId)
          .maybeSingle();
      if (tradeRow == null) {
        throw const TradeNotFoundFailure();
      }
      final trade = Map<String, dynamic>.from(tradeRow);
      final managerId = await _currentManagerIdOrNull();

      final parallel = await (
        _client
            .from('v_trade_sides_blind')
            .select(
              'trade_id, season_id, manager_id, display_name, '
              'players_received, players',
            )
            .eq('trade_id', tradeId),
        _client
            .from('v_trade_vote_summary')
            .select(
              'trade_id, season_id, total_votes, votes_fair, has_voted',
            )
            .eq('trade_id', tradeId)
            .maybeSingle(),
        _client
            .from('v_trade_evaluation')
            .select(
              'trade_id, season_id, week, manager_id, display_name, '
              'players_received, points_received',
            )
            .eq('trade_id', tradeId),
        _fetchMyVote(tradeId: tradeId, managerId: managerId),
      ).wait;

      final summary = parallel.$2 == null
          ? null
          : Map<String, dynamic>.from(parallel.$2!);
      final myVote = parallel.$4;
      final hasVoted =
          (summary?['has_voted'] as bool? ?? false) || myVote != null;

      // Breakdown erst nach eigener Stimme — kein Spoiler vor dem Voting.
      final breakdownRows = hasVoted
          ? _mapRows(
              await _client
                  .from('v_trade_vote_breakdown')
                  .select(
                    'trade_id, winner_manager_id, label, votes, pct',
                  )
                  .eq('trade_id', tradeId),
            )
          : const <Map<String, dynamic>>[];

      return TradeTribunalMappers.tribunal(
        tradeRow: trade,
        sideRows: _mapRows(parallel.$1),
        summaryRow: summary,
        myVoteRow: myVote,
        breakdownRows: breakdownRows,
        evaluationRows: _mapRows(parallel.$3),
      );
    });
  }

  @override
  Future<void> castVote(CastTradeVoteInput input) {
    return _guard(() async {
      if (input.tradeId.isEmpty || input.voterManagerId.isEmpty) {
        throw const TradeValidationFailure();
      }

      final comment = input.comment?.trim();
      await _client.from('trade_votes').upsert(
        {
          'trade_id': input.tradeId,
          'voter_manager_id': input.voterManagerId,
          'winner_manager_id': input.winnerManagerId,
          'comment': (comment == null || comment.isEmpty) ? null : comment,
        },
        onConflict: 'trade_id,voter_manager_id',
      );
    });
  }

  Future<Map<String, dynamic>?> _fetchMyVote({
    required String tradeId,
    required String? managerId,
  }) async {
    if (managerId == null) return null;
    final row = await _client
        .from('trade_votes')
        .select(
          'id, trade_id, voter_manager_id, winner_manager_id, comment',
        )
        .eq('trade_id', tradeId)
        .eq('voter_manager_id', managerId)
        .maybeSingle();
    if (row == null) return null;
    return Map<String, dynamic>.from(row);
  }

  Future<String?> _currentManagerIdOrNull() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await _client
        .from('managers')
        .select('id')
        .eq('user_id', userId)
        .limit(1)
        .maybeSingle();
    return row?['id'] as String?;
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
