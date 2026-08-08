import 'package:sunday_madness_official/features/trades/domain/entities/cast_trade_vote_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';
import 'package:sunday_madness_official/features/trades/domain/repositories/trade_tribunal_repository.dart';

/// Test-Double für den Tribunal-Screen ohne Netzwerkkontakt.
class FakeTradeTribunalRepository implements TradeTribunalRepository {
  FakeTradeTribunalRepository({
    this.tribunal = const TradeTribunal(
      tradeId: 'trade-1',
      seasonId: 'season-1',
      sides: [],
      hasVoted: false,
      totalVotes: 0,
      breakdown: [],
      evaluation: [],
    ),
  });

  final TradeTribunal tribunal;
  CastTradeVoteInput? lastVote;

  @override
  Future<TradeTribunal> fetchTribunal(String tradeId) async => tribunal;

  @override
  Future<void> castVote(CastTradeVoteInput input) async {
    lastVote = input;
  }
}
