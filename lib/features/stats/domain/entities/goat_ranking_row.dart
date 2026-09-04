/// Eine Zeile aus `v_league_goat_ranking` inkl. Score-Bausteine.
///
/// Die View zählt nur abgeschlossene Saisons (`seasons.is_complete`).
class GoatRankingRow {
  const GoatRankingRow({
    required this.managerId,
    required this.displayName,
    required this.championships,
    required this.playoffAppearances,
    required this.goatScore,
    this.winPct,
    this.ppg,
  });

  final String managerId;
  final String displayName;
  final int championships;
  final int playoffAppearances;
  final double goatScore;
  final double? winPct;
  final double? ppg;

  /// Titel-Anteil laut View-Formel (`championships * 40`).
  double get titlesContribution => championships * 40;

  /// Playoff-Anteil (`playoff_appearances * 5`).
  double get playoffsContribution => playoffAppearances * 5;

  /// Win-%-Anteil (`win_pct * 60`); null wenn kein Wert.
  double? get winPctContribution =>
      winPct == null ? null : winPct! * 60;
}
