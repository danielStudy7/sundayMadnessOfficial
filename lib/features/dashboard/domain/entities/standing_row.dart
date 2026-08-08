/// Eine Zeile der aktuellen Saison-Tabelle.
class StandingRow {
  const StandingRow({
    required this.managerId,
    required this.displayName,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.pointsFor,
    required this.pointsAgainst,
    required this.madePlayoffs,
    this.regularSeasonRank,
    this.finalRank,
  });

  final String managerId;
  final String displayName;
  final int wins;
  final int losses;
  final int ties;
  final double pointsFor;
  final double pointsAgainst;
  final bool madePlayoffs;
  final int? regularSeasonRank;
  final int? finalRank;

  /// Anzeigerang: Regular-Season-Rang, sonst `null` (UI zeigt „–“).
  int? get displayRank => regularSeasonRank ?? finalRank;

  /// `W-L` bzw. `W-L-T` wenn Unentschieden vorhanden.
  String get record {
    if (ties == 0) {
      return '$wins-$losses';
    }
    return '$wins-$losses-$ties';
  }
}
