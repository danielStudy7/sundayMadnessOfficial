/// Teilnehmer- und Tabellenzeile (`season_entries` + Manager-Name).
class SeasonParticipant {
  const SeasonParticipant({
    required this.id,
    required this.seasonId,
    required this.managerId,
    required this.displayName,
    this.wins = 0,
    this.losses = 0,
    this.ties = 0,
    this.pointsFor = 0,
    this.pointsAgainst = 0,
    this.regularSeasonRank,
    this.finalRank,
    this.madePlayoffs = false,
  });

  final String id;
  final String seasonId;
  final String managerId;
  final String displayName;
  final int wins;
  final int losses;
  final int ties;
  final double pointsFor;
  final double pointsAgainst;
  final int? regularSeasonRank;
  final int? finalRank;
  final bool madePlayoffs;

  String get record {
    if (ties == 0) {
      return '$wins-$losses';
    }
    return '$wins-$losses-$ties';
  }
}
