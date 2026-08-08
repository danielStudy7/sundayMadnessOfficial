/// Kurzinfo zu einer Liga-Saison für den Saison-Wechsler.
class DashboardSeason {
  const DashboardSeason({
    required this.id,
    required this.year,
    this.isComplete = false,
  });

  final String id;
  final int year;
  final bool isComplete;
}
