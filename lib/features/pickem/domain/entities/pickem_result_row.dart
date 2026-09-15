/// Bewerteter Tipp aus `v_pickem_results` inkl. Namen für die UI.
class PickemResultRow {
  const PickemResultRow({
    required this.matchupId,
    required this.seasonId,
    required this.week,
    required this.managerId,
    required this.homeManagerId,
    required this.homeName,
    required this.awayManagerId,
    required this.awayName,
    this.pickId,
    this.predictedWinnerId,
    this.predictedWinnerName,
    this.actualWinnerId,
    this.actualWinnerName,
    this.isCorrect,
  });

  final String? pickId;
  final String matchupId;
  final String seasonId;
  final int week;
  final String managerId;
  final String? predictedWinnerId;
  final String? predictedWinnerName;
  final String? actualWinnerId;
  final String? actualWinnerName;
  final String homeManagerId;
  final String homeName;
  final String awayManagerId;
  final String awayName;

  /// `null` bei Unentschieden (neutral).
  final bool? isCorrect;

  bool get hasPick => predictedWinnerId != null;
}
