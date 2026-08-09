/// Spieltag-Fristen und Abschlussstatus für eine Saison-Woche.
class PickemWeekConfig {
  const PickemWeekConfig({
    required this.seasonId,
    required this.week,
    required this.isClosed,
    required this.hasOpenMatchups,
    required this.matchupCount,
    this.pickDeadlineAt,
    this.closesAt,
    this.closedAt,
  });

  final String seasonId;
  final int week;
  final DateTime? pickDeadlineAt;
  final DateTime? closesAt;
  final DateTime? closedAt;
  final bool isClosed;
  final bool hasOpenMatchups;
  final int matchupCount;

  bool get picksLocked {
    if (isClosed) {
      return true;
    }
    final deadline = pickDeadlineAt;
    if (deadline == null) {
      return false;
    }
    return !DateTime.now().isBefore(deadline);
  }
}
