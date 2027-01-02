/// Eine für die verknüpfte Sleeper-Liga gefundene Saison.
class SleeperAvailableSeason {
  const SleeperAvailableSeason({
    required this.year,
    required this.sleeperLeagueId,
    this.status,
  });

  final int year;
  final String sleeperLeagueId;

  /// Sleeper-Status, z. B. `complete`, `in_season`, `pre_draft`.
  final String? status;
}
