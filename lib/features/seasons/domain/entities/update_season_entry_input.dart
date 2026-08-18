class UpdateSeasonEntryInput {
  const UpdateSeasonEntryInput({
    required this.entryId,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.pointsFor,
    required this.pointsAgainst,
    this.regularSeasonRank,
    this.finalRank,
    this.madePlayoffs = false,
  });

  final String entryId;
  final int wins;
  final int losses;
  final int ties;
  final double pointsFor;
  final double pointsAgainst;
  final int? regularSeasonRank;
  final int? finalRank;
  final bool madePlayoffs;
}
