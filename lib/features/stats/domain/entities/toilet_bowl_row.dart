/// Eine Zeile aus `v_toilet_bowl` (Last-Place-Historie).
class ToiletBowlRow {
  const ToiletBowlRow({
    required this.managerId,
    required this.displayName,
    required this.lastPlaces,
    this.bestFinish,
    this.avgFinish,
  });

  final String managerId;
  final String displayName;
  final int lastPlaces;
  final int? bestFinish;
  final double? avgFinish;
}
