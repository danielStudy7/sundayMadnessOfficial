/// Eine Highlight-Karte auf dem Liga-Dashboard (Champion, Top-Scorer, GOAT).
class DashboardHighlight {
  const DashboardHighlight({
    required this.managerId,
    required this.displayName,
    this.value,
    this.valueLabel,
  });

  final String managerId;
  final String displayName;

  /// Optionaler Nebenwert, z. B. PPG oder GOAT-Score.
  final double? value;

  /// Kurzes Label für [value], z. B. `PPG` oder `Score`.
  final String? valueLabel;
}
