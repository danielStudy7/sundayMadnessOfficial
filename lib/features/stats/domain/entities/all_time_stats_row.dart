/// Eine Zeile aus `v_league_all_time_stats`: Karriere-Werte eines Managers.
///
/// Die View zählt nur abgeschlossene Saisons (`seasons.is_complete`).
class AllTimeStatsRow {
  const AllTimeStatsRow({
    required this.managerId,
    required this.displayName,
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

  final String managerId;
  final String displayName;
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

  String get record => ties > 0 ? '$wins–$losses–$ties' : '$wins–$losses';

  /// PPG minus PAPG — null, sobald einer der Werte fehlt.
  double? get pointsDiffPerGame {
    final scored = ppg;
    final conceded = papg;
    if (scored == null || conceded == null) {
      return null;
    }
    return scored - conceded;
  }
}
