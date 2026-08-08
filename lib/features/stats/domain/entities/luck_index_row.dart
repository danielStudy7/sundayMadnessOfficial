/// Eine Zeile aus `v_luck_index` (All-Play vs. reale Win-%).
class LuckIndexRow {
  const LuckIndexRow({
    required this.managerId,
    required this.displayName,
    required this.luck,
    this.actualWinPct,
    this.expectedWinPct,
  });

  final String managerId;
  final String displayName;
  final double luck;
  final double? actualWinPct;
  final double? expectedWinPct;

  bool get isLucky => luck > 0;
  bool get isUnlucky => luck < 0;
}
