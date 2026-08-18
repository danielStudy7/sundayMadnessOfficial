class UpdateSeasonInput {
  const UpdateSeasonInput({
    required this.seasonId,
    required this.year,
    required this.regularSeasonGames,
    required this.isComplete,
    this.championId,
    this.runnerUpId,
    this.toiletBowlId,
  });

  final String seasonId;
  final int year;
  final int regularSeasonGames;
  final bool isComplete;
  final String? championId;
  final String? runnerUpId;
  final String? toiletBowlId;
}
