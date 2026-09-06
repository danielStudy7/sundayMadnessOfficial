/// All-Time-Kennzahlen aus `v_all_time_stats` (nur abgeschlossene Saisons).
class ManagerAllTimeStats {
  const ManagerAllTimeStats({
    required this.seasons,
    required this.totalPf,
    required this.totalPa,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.games,
    required this.playoffAppearances,
    this.ppg,
    this.papg,
    this.winPct,
  });

  static const empty = ManagerAllTimeStats(
    seasons: 0,
    totalPf: 0,
    totalPa: 0,
    wins: 0,
    losses: 0,
    ties: 0,
    games: 0,
    playoffAppearances: 0,
  );

  final int seasons;
  final double totalPf;
  final double totalPa;
  final int wins;
  final int losses;
  final int ties;
  final int games;
  final int playoffAppearances;
  final double? ppg;
  final double? papg;
  final double? winPct;

  bool get hasData => seasons > 0 || games > 0;
}
