/// Zufälliger Ligafakt aus `random_league_fact`.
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
