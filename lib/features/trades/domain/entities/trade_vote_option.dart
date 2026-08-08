/// Eine Option in der Stimmenverteilung (`v_trade_vote_breakdown`).
class TradeVoteOption {
  const TradeVoteOption({
    required this.label,
    required this.votes,
    required this.pct,
    required this.isMyVote,
    this.winnerManagerId,
  });

  /// `null` = „Fairer Deal“.
  final String? winnerManagerId;
  final String label;
  final int votes;
  final double pct;
  final bool isMyVote;
}
