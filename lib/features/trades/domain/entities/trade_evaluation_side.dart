/// Bewertete Trade-Seite aus `v_trade_evaluation` (Auflösung).
class TradeEvaluationSide {
  const TradeEvaluationSide({
    required this.managerId,
    required this.displayName,
    required this.playersReceived,
    this.pointsReceived,
  });

  final String managerId;
  final String displayName;
  final int playersReceived;
  final double? pointsReceived;
}
