/// Manager, der einer Saison zugeordnet werden kann.
class SeasonManagerOption {
  const SeasonManagerOption({
    required this.id,
    required this.displayName,
    this.isActive = true,
    this.isLeagueMember = false,
  });

  final String id;
  final String displayName;
  final bool isActive;
  final bool isLeagueMember;
}
