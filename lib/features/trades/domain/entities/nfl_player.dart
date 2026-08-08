class NflPlayer {
  const NflPlayer({
    required this.id,
    required this.name,
    this.position,
    this.nflTeam,
  });

  final String id;
  final String name;
  final String? position;
  final String? nflTeam;
}
