class CastMatchupPickInput {
  const CastMatchupPickInput({
    required this.matchupId,
    required this.managerId,
    required this.predictedWinnerId,
  });

  final String matchupId;
  final String managerId;
  final String predictedWinnerId;
}
