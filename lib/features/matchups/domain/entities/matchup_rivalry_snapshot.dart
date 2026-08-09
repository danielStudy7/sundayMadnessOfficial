/// H2H-/Rivalitäts-Kurzinfo für die Matchup-Detailseite.
class MatchupRivalrySnapshot {
  const MatchupRivalrySnapshot({
    required this.games,
    required this.homeWins,
    required this.awayWins,
    required this.ties,
    this.avgPfHome,
    this.avgPaHome,
    this.lastMeetingWeek,
    this.lastMeetingYear,
    this.lastHomePoints,
    this.lastAwayPoints,
  });

  final int games;
  final int homeWins;
  final int awayWins;
  final int ties;
  final double? avgPfHome;
  final double? avgPaHome;
  final int? lastMeetingWeek;
  final int? lastMeetingYear;
  final double? lastHomePoints;
  final double? lastAwayPoints;

  bool get hasHistory => games > 0;
}
