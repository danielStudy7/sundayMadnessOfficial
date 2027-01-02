/// Rohdaten einer Liga, aus denen die App Funfacts baut.
class LeagueFactSnapshot {
  const LeagueFactSnapshot({
    required this.leagueId,
    required this.managerNames,
    required this.seasons,
    required this.weeklyScores,
    required this.matchups,
    required this.seasonPoints,
  });

  final String leagueId;
  final Map<String, String> managerNames;
  final List<LeagueFactSeason> seasons;
  final List<LeagueFactWeeklyScore> weeklyScores;
  final List<LeagueFactMatchup> matchups;
  final List<LeagueFactSeasonPoints> seasonPoints;
}

class LeagueFactSeason {
  const LeagueFactSeason({
    required this.seasonId,
    required this.year,
    required this.isComplete,
    this.championId,
  });

  final String seasonId;
  final int year;
  final bool isComplete;
  final String? championId;
}

class LeagueFactWeeklyScore {
  const LeagueFactWeeklyScore({
    required this.seasonId,
    required this.year,
    required this.week,
    required this.managerId,
    required this.score,
  });

  final String seasonId;
  final int year;
  final int week;
  final String managerId;
  final double score;
}

class LeagueFactMatchup {
  const LeagueFactMatchup({
    required this.seasonId,
    required this.year,
    required this.week,
    required this.homeManagerId,
    required this.awayManagerId,
    required this.homePoints,
    required this.awayPoints,
  });

  final String seasonId;
  final int year;
  final int week;
  final String homeManagerId;
  final String awayManagerId;
  final double homePoints;
  final double awayPoints;
}

class LeagueFactSeasonPoints {
  const LeagueFactSeasonPoints({
    required this.seasonId,
    required this.year,
    required this.managerId,
    required this.pointsFor,
  });

  final String seasonId;
  final int year;
  final String managerId;
  final double pointsFor;
}
