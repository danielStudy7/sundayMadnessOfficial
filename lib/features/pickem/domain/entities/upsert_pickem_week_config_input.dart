class UpsertPickemWeekConfigInput {
  const UpsertPickemWeekConfigInput({
    required this.seasonId,
    required this.week,
    this.pickDeadlineAt,
    this.closesAt,
  });

  final String seasonId;
  final int week;
  final DateTime? pickDeadlineAt;
  final DateTime? closesAt;
}
