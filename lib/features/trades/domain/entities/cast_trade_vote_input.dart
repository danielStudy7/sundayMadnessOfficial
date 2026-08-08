/// Upsert einer Tribunal-Stimme (`trade_votes`).
class CastTradeVoteInput {
  const CastTradeVoteInput({
    required this.tradeId,
    required this.voterManagerId,
    this.winnerManagerId,
    this.comment,
  });

  final String tradeId;
  final String voterManagerId;

  /// `null` = Stimme für „Fairer Deal“.
  final String? winnerManagerId;
  final String? comment;
}
