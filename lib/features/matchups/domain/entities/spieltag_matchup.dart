/// Matchup einer Woche inkl. Manager-Namen für Listen und Detail.
class SpieltagMatchup {
  const SpieltagMatchup({
    required this.id,
    required this.seasonId,
    required this.leagueId,
    required this.week,
    required this.homeManagerId,
    required this.homeName,
    required this.awayManagerId,
    required this.awayName,
    required this.homePoints,
    required this.awayPoints,
    required this.isFinal,
    required this.isPlayoff,
    required this.isConsolation,
  });

  final String id;
  final String seasonId;
  final String leagueId;
  final int week;
  final String homeManagerId;
  final String homeName;
  final String awayManagerId;
  final String awayName;
  final double homePoints;
  final double awayPoints;
  final bool isFinal;
  final bool isPlayoff;
  final bool isConsolation;

  bool get isOpen => !isFinal;
}
