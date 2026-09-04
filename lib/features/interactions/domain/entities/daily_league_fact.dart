/// Zufälliger Ligafakt aus `v_league_facts`.
class DailyLeagueFact {
  const DailyLeagueFact({
    required this.category,
    required this.fact,
    this.managerId,
    this.year,
  });

  final String category;
  final String fact;
  final String? managerId;
  final int? year;
}
