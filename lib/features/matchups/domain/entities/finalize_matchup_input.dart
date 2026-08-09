class FinalizeMatchupInput {
  const FinalizeMatchupInput({
    required this.matchupId,
    required this.homePoints,
    required this.awayPoints,
  });

  final String matchupId;
  final double homePoints;
  final double awayPoints;
}
