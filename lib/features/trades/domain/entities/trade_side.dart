/// Eine Seite eines Trades laut `v_trade_evaluation` (Empfänger-Perspektive).
class TradeSide {
  const TradeSide({
    required this.managerId,
    required this.displayName,
    required this.playersReceived,
    required this.pointsReceived,
    required this.isWinner,
  });

  final String managerId;
  final String displayName;
  final int playersReceived;
  final double? pointsReceived;
  final bool isWinner;
}
