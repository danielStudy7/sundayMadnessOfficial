/// Eine Home/Away-Paarung für den Spieltag.
class MatchupPairInput {
  const MatchupPairInput({
    required this.homeManagerId,
    required this.awayManagerId,
  });

  final String homeManagerId;
  final String awayManagerId;
}
