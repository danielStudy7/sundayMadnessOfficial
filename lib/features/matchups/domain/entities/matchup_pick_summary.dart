/// Community- und Eigen-Tipp für ein Matchup.
class MatchupPickSummary {
  const MatchupPickSummary({
    required this.homePickCount,
    required this.awayPickCount,
    this.myPredictedWinnerId,
  });

  final int homePickCount;
  final int awayPickCount;
  final String? myPredictedWinnerId;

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

  bool get hasPicked => myPredictedWinnerId != null;
}
