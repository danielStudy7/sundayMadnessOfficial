class CreateSeasonInput {
  const CreateSeasonInput({
    required this.leagueId,
    required this.year,
    required this.regularSeasonGames,
    required this.managerIds,
    this.isComplete = false,
  });

  final String leagueId;
  final int year;
  final int regularSeasonGames;
  final List<String> managerIds;
  final bool isComplete;
}
