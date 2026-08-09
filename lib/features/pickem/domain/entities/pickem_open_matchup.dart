/// Duell auf dem Tip-Board (offen, gesperrt oder final).
class PickemOpenMatchup {
  const PickemOpenMatchup({
    required this.matchupId,
    required this.seasonId,
    required this.leagueId,
    required this.year,
    required this.week,
    required this.homeManagerId,
    required this.homeName,
    required this.awayManagerId,
    required this.awayName,
    required this.hasPicked,
    required this.picksOpen,
    required this.isFinal,
    this.myPick,
    this.homePoints = 0,
    this.awayPoints = 0,
    this.homePickCount = 0,
    this.awayPickCount = 0,
    this.pickDeadlineAt,
    this.closesAt,
    this.closedAt,
  });

  final String matchupId;
  final String seasonId;
  final String leagueId;
  final int year;
  final int week;
  final String homeManagerId;
  final String homeName;
  final String awayManagerId;
  final String awayName;
  final bool hasPicked;
  final String? myPick;
  final bool picksOpen;
  final bool isFinal;
  final double homePoints;
  final double awayPoints;

  /// Anonyme Community-Tipps (ohne Tipper-Namen).
  final int homePickCount;
  final int awayPickCount;

  final DateTime? pickDeadlineAt;
  final DateTime? closesAt;
  final DateTime? closedAt;

  bool get pickedHome => myPick == homeManagerId;
  bool get pickedAway => myPick == awayManagerId;

  int get totalPicks => homePickCount + awayPickCount;

  double get homeShare {
    if (totalPicks == 0) {
      return 0;
    }
    return homePickCount / totalPicks;
  }

  double get awayShare {
    if (totalPicks == 0) {
      return 0;
    }
    return awayPickCount / totalPicks;
  }

  /// Dezimale Quote aus dem Tip-Anteil (1 / share).
  double? get homeOdds => _oddsFromShare(homeShare);

  double? get awayOdds => _oddsFromShare(awayShare);

  static double? _oddsFromShare(double share) {
    if (share <= 0) {
      return null;
    }
    return 1 / share;
  }
}
