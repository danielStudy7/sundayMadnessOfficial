import 'package:sunday_madness_official/features/trades/domain/entities/cast_trade_vote_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';

/// Trade-Tribunal: blinde Seiten, Abstimmung, Ergebnis, Auflösung.
/// Alle Methoden werfen bei Fehlern eine [TradeFailure].
abstract interface class TradeTribunalRepository {
  /// Lädt Meta, blinde Seiten, eigene Stimme und (nach Vote) Breakdown.
  Future<TradeTribunal> fetchTribunal(String tradeId);

  /// Upsert auf `trade_votes` (unique: trade_id + voter_manager_id).
  Future<void> castVote(CastTradeVoteInput input);
}
