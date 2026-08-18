/// Reduziertes Matchup für die Tabellen-Berechnung aus finalen Regular-Season-Spielen.
class SeasonMatchupResult {
  const SeasonMatchupResult({
    required this.homeManagerId,
    required this.awayManagerId,
    required this.homePoints,
    required this.awayPoints,
    required this.isFinal,
    required this.isPlayoff,
    required this.isConsolation,
  });

  final String homeManagerId;
  final String awayManagerId;
  final double homePoints;
  final double awayPoints;
  final bool isFinal;
  final bool isPlayoff;
  final bool isConsolation;

  bool get countsForStandings => isFinal && !isPlayoff && !isConsolation;
}
