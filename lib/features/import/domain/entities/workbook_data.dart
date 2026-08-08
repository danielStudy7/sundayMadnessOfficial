/// Geparste Excel-Saison-Summen (Format wie Privat2.xlsx).
class WorkbookData {
  const WorkbookData({
    required this.managers,
    required this.seasons,
    required this.warnings,
  });

  /// display_name → status (`active` | `ausgetreten`)
  final Map<String, String> managers;
  final List<SeasonDraft> seasons;
  final List<String> warnings;
}

class SeasonDraft {
  const SeasonDraft({
    required this.year,
    required this.regularSeasonGames,
    required this.championName,
    required this.entries,
  });

  final int year;
  final int regularSeasonGames;
  final String? championName;
  final List<EntryDraft> entries;

  int get numTeams => entries.length;
}

class EntryDraft {
  const EntryDraft({
    required this.displayName,
    required this.pointsFor,
    required this.pointsAgainst,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.regularSeasonRank,
    required this.finalRank,
    required this.madePlayoffs,
  });

  final String displayName;
  final double pointsFor;
  final double pointsAgainst;
  final int wins;
  final int losses;
  final int ties;
  final int regularSeasonRank;
  final int finalRank;
  final bool madePlayoffs;
}

/// Kurzfassung nach einem erfolgreichen Import.
class SeasonImportResult {
  const SeasonImportResult({
    required this.managerCount,
    required this.seasonCount,
    required this.warnings,
  });

  final int managerCount;
  final int seasonCount;
  final List<String> warnings;
}
