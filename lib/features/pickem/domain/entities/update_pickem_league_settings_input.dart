class UpdatePickemLeagueSettingsInput {
  const UpdatePickemLeagueSettingsInput({
    required this.leagueId,
    required this.pickDeadlineDow,
    required this.pickDeadlineHour,
    required this.pickDeadlineMinute,
    required this.closeDow,
    required this.closeHour,
    required this.closeMinute,
  });

  final String leagueId;
  final int pickDeadlineDow;
  final int pickDeadlineHour;
  final int pickDeadlineMinute;
  final int closeDow;
  final int closeHour;
  final int closeMinute;
}
