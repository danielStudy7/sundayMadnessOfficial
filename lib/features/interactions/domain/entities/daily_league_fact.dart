/// Ein Funfact aus Ligadaten der App.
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
