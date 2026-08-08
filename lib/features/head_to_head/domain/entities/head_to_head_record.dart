/// Bilanz aus `v_head_to_head` aus Sicht von [managerId] gegen [opponentId].
class HeadToHeadRecord {
  const HeadToHeadRecord({
    required this.managerId,
    required this.opponentId,
    required this.managerName,
    required this.opponentName,
    required this.games,
    required this.wins,
    required this.losses,
    required this.ties,
    this.avgPf,
    this.avgPa,
    this.biggestWinMargin,
  });

  final String managerId;
  final String opponentId;
  final String managerName;
  final String opponentName;
  final int games;
  final int wins;
  final int losses;
  final int ties;
  final double? avgPf;
  final double? avgPa;
  final double? biggestWinMargin;

  bool get hasGames => games > 0;

  /// Anteil Siege an entschiedenen Spielen (ohne Unentschieden); 0 wenn keines.
  double get winShare {
    final decided = wins + losses;
    if (decided == 0) {
      return 0;
    }
    return wins / decided;
  }
}
