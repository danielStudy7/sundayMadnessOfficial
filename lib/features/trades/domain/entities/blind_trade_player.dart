/// Spieler auf einer blinden Trade-Seite (`v_trade_sides_blind.players`).
class BlindTradePlayer {
  const BlindTradePlayer({
    required this.name,
    this.position,
    this.nflTeam,
  });

  final String name;
  final String? position;
  final String? nflTeam;
}
