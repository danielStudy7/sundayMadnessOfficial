class TradeItemDetail {
  const TradeItemDetail({
    required this.id,
    required this.fromManagerId,
    required this.toManagerId,
    required this.playerId,
    required this.playerName,
    this.pointsAfter,
  });

  final String id;
  final String fromManagerId;
  final String toManagerId;
  final String playerId;
  final String playerName;
  final double? pointsAfter;
}
