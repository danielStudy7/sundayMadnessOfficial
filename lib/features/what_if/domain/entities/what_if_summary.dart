/// Zusammenfassung aus `v_what_if_summary`: echte Bilanz vs. Alternativen.
class WhatIfSummary {
  const WhatIfSummary({
    required this.seasonId,
    required this.managerId,
    required this.actualWins,
    required this.actualLosses,
    required this.actualTies,
    required this.bestCaseWins,
    required this.worstCaseWins,
    this.avgWinsAllSchedules,
    this.winsVsAverage,
  });

  final String seasonId;
  final String managerId;
  final int actualWins;
  final int actualLosses;
  final int actualTies;
  final int bestCaseWins;
  final int worstCaseWins;
  final double? avgWinsAllSchedules;
  final double? winsVsAverage;

  int get games => actualWins + actualLosses + actualTies;

  /// Gerundete Ø-Siege für den Narrativ-Satz.
  int get avgWinsRounded {
    final avg = avgWinsAllSchedules;
    if (avg == null) {
      return actualWins;
    }
    return avg.round();
  }

  /// Geschätzte Ø-Niederlagen (Spiele ohne Unentschieden minus Ø-Siege).
  int get avgLossesRounded {
    final decided = actualWins + actualLosses;
    final avgW = avgWinsRounded.clamp(0, decided);
    return decided - avgW;
  }
}
