/// Ein Punkt im Karriere-Rangverlauf (`final_rank` je Saisonjahr).
class CareerRankPoint {
  const CareerRankPoint({
    required this.year,
    required this.finalRank,
  });

  final int year;
  final int finalRank;
}
