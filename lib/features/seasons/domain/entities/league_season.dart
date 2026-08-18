/// Eine Liga-Saison (`seasons`) für die Admin-Pflege.
class LeagueSeason {
  const LeagueSeason({
    required this.id,
    required this.leagueId,
    required this.year,
    required this.isComplete,
    this.regularSeasonGames,
    this.numTeams,
    this.championId,
    this.runnerUpId,
    this.toiletBowlId,
  });

  final String id;
  final String leagueId;
  final int year;
  final bool isComplete;
  final int? regularSeasonGames;
  final int? numTeams;
  final String? championId;
  final String? runnerUpId;
  final String? toiletBowlId;
}
