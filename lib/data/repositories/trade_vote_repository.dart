import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/trade_side_blind.dart';
import 'package:sunday_madness_official/data/models/trade_vote.dart';
import 'package:sunday_madness_official/data/models/trade_vote_breakdown.dart';
import 'package:sunday_madness_official/data/models/trade_vote_summary.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table and view access for the trade tribunal.
class TradeVoteRepository with SupabaseRepositoryBase {
  TradeVoteRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<TradeVote>> fetchVotes(String tradeId) async {
    final rows = await client
        .from('trade_votes')
        .select()
        .eq('trade_id', tradeId)
        .order('created_at');
    return mapRows(rows).map(TradeVote.fromJson).toList(growable: false);
  }

  Future<TradeVote?> fetchVote({
    required String tradeId,
    required String voterManagerId,
  }) async {
    final row = await client
        .from('trade_votes')
        .select()
        .eq('trade_id', tradeId)
        .eq('voter_manager_id', voterManagerId)
        .maybeSingle();
    if (row == null) return null;
    return TradeVote.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<TradeSideBlind>> fetchSidesBlind({
    String? seasonId,
    String? tradeId,
  }) async {
    var query = client.from('v_trade_sides_blind').select();
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (tradeId != null) {
      query = query.eq('trade_id', tradeId);
    }
    final rows = await query;
    return mapRows(rows).map(TradeSideBlind.fromJson).toList(growable: false);
  }

  Future<List<TradeVoteBreakdown>> fetchVoteBreakdown(String tradeId) async {
    final rows = await client
        .from('v_trade_vote_breakdown')
        .select()
        .eq('trade_id', tradeId);
    return mapRows(rows)
        .map(TradeVoteBreakdown.fromJson)
        .toList(growable: false);
  }

  Future<List<TradeVoteSummary>> fetchVoteSummaries({
    String? seasonId,
    String? tradeId,
  }) async {
    var query = client.from('v_trade_vote_summary').select();
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (tradeId != null) {
      query = query.eq('trade_id', tradeId);
    }
    final rows = await query;
    return mapRows(rows)
        .map(TradeVoteSummary.fromJson)
        .toList(growable: false);
  }

  /// Upsert: Stimme ist änderbar (unique `trade_id, voter_manager_id`).
  /// [winnerManagerId] `null` = „Fairer Deal“.
  Future<void> upsertVote({
    required String tradeId,
    required String voterManagerId,
    String? winnerManagerId,
    String? comment,
  }) async {
    final trimmed = comment?.trim();
    await client.from('trade_votes').upsert(
      {
        'trade_id': tradeId,
        'voter_manager_id': voterManagerId,
        'winner_manager_id': winnerManagerId,
        'comment': (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      },
      onConflict: 'trade_id,voter_manager_id',
    );
  }
}
