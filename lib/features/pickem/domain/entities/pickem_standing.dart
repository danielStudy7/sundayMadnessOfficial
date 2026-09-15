/// Saison-Rangliste aus `v_pickem_standings`.
class PickemStanding {
  const PickemStanding({
    required this.seasonId,
    required this.managerId,
    required this.displayName,
    required this.picksGraded,
    required this.correct,
    this.accuracyPct,
  });

  final String seasonId;
  final String managerId;
  final String displayName;

  /// Finale Duelle der Saison — auch nicht getippte Spiele.
  final int picksGraded;
  final int correct;
  final double? accuracyPct;
}
