/// Nachträgliche Aktualisierung von `trade_items.points_after`.
class TradeItemPointsUpdate {
  const TradeItemPointsUpdate({
    required this.itemId,
    required this.pointsAfter,
  });

  final String itemId;

  /// `null` leert die Punkte (noch keine Bewertung).
  final double? pointsAfter;
}
