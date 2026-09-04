/// Trophäen-Zähler aus `v_trophy_room`.
class TrophyRoom {
  const TrophyRoom({
    required this.championships,
    required this.runnerUps,
    required this.regularSeasonTitles,
  });

  static const empty = TrophyRoom(
    championships: 0,
    runnerUps: 0,
    regularSeasonTitles: 0,
  );

  final int championships;
  final int runnerUps;
  final int regularSeasonTitles;

  bool get hasAny =>
      championships > 0 || runnerUps > 0 || regularSeasonTitles > 0;
}
