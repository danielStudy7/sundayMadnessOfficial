class AwardSeasonOption {
  const AwardSeasonOption({
    required this.id,
    required this.year,
    required this.leagueName,
  });

  final String id;
  final int year;
  final String leagueName;

  String get label => '$leagueName · $year';
}
