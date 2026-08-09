/// Eine Zeile aus `v_what_if_schedule`: Bilanz mit dem Spielplan von [scheduleOf].
class WhatIfScheduleRow {
  const WhatIfScheduleRow({
    required this.seasonId,
    required this.managerId,
    required this.scheduleOf,
    required this.scheduleOfName,
    required this.games,
    required this.wins,
    required this.losses,
    required this.ties,
    this.winPct,
    this.isActual = false,
  });

  final String seasonId;
  final String managerId;

  /// Manager, dessen Gegner übernommen wurden (oder eigener bei [isActual]).
  final String scheduleOf;
  final String scheduleOfName;
  final int games;
  final int wins;
  final int losses;
  final int ties;
  final double? winPct;

  /// Synthetische Zeile für den echten Spielplan (hervorgehoben).
  final bool isActual;

  String get recordLabel {
    if (ties > 0) {
      return '$wins-$losses-$ties';
    }
    return '$wins-$losses';
  }
}
