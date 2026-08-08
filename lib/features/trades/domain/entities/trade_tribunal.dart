import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_side.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_evaluation_side.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_vote_option.dart';

/// Aggregat für den Trade-Tribunal-Screen.
///
/// [breakdown] und [evaluation] nur sinnvoll nutzen, wenn [hasVoted] —
/// die UI blendet Ergebnisse und Auflösung vor der eigenen Stimme aus.
class TradeTribunal {
  const TradeTribunal({
    required this.tradeId,
    required this.seasonId,
    required this.sides,
    required this.hasVoted,
    required this.totalVotes,
    required this.breakdown,
    required this.evaluation,
    this.week,
    this.executedAt,
    this.note,
    this.myWinnerManagerId,
    this.myComment,
    this.myVoteIsFair = false,
  });

  final String tradeId;
  final String seasonId;
  final int? week;
  final DateTime? executedAt;
  final String? note;
  final List<BlindTradeSide> sides;
  final bool hasVoted;
  final int totalVotes;

  /// Gewählte Manager-ID; irrelevant wenn [myVoteIsFair] oder ![hasVoted].
  final String? myWinnerManagerId;
  final bool myVoteIsFair;
  final String? myComment;
  final List<TradeVoteOption> breakdown;
  final List<TradeEvaluationSide> evaluation;
}
