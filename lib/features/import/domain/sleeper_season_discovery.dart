/// Reine Sleeper-Saison-Discovery, analog zur Edge Function.
class SleeperSeasonRef {
  const SleeperSeasonRef({
    required this.year,
    required this.sleeperLeagueId,
    this.status,
    this.name,
    this.previousLeagueId,
  });

  final int year;
  final String sleeperLeagueId;
  final String? status;
  final String? name;
  final String? previousLeagueId;
}

abstract final class SleeperSeasonDiscovery {
  static const int minSleeperSeason = 2017;
  static final RegExp sleeperIdRe = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  static String? asSleeperId(Object? value) {
    if (value == null) {
      return null;
    }
    final id = value.toString().trim();
    if (id.isEmpty || id == '0' || !sleeperIdRe.hasMatch(id)) {
      return null;
    }
    return id;
  }

  static int? parseSeasonYear(Object? value) {
    final year = int.tryParse(value?.toString() ?? '');
    if (year == null || year < 2000 || year > 2100) {
      return null;
    }
    return year;
  }

  static String normalizeLeagueName(String? name) =>
      (name ?? '').trim().toLowerCase();

  static SleeperSeasonRef? seasonRefFromLeague({
    required String leagueId,
    required Map<String, Object?> league,
  }) {
    final year = parseSeasonYear(league['season']);
    if (year == null) {
      return null;
    }
    final rawName = league['name']?.toString().trim();
    return SleeperSeasonRef(
      year: year,
      sleeperLeagueId: leagueId,
      status: league['status']?.toString(),
      name: (rawName == null || rawName.isEmpty) ? null : rawName,
      previousLeagueId: asSleeperId(league['previous_league_id']),
    );
  }

  static List<int> yearsToScan({
    required List<int> knownYears,
    required int? currentNflYear,
  }) {
    final years = <int>{};
    for (final year in knownYears) {
      if (year >= minSleeperSeason && year <= 2100) {
        years.add(year);
      }
    }
    final maxKnown = knownYears.isEmpty
        ? null
        : knownYears.reduce((a, b) => a > b ? a : b);
    final to = [
      if (currentNflYear != null && currentNflYear >= minSleeperSeason)
        currentNflYear,
      ?maxKnown,
    ];
    if (to.isNotEmpty) {
      final end = to.reduce((a, b) => a > b ? a : b);
      for (var year = minSleeperSeason; year <= end; year++) {
        years.add(year);
      }
    }
    final sorted = years.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  static bool leagueBelongsToChain({
    required SleeperSeasonRef candidate,
    required Set<String> knownIds,
    required Set<String> knownPreviousIds,
    required String? leagueName,
  }) {
    if (knownIds.contains(candidate.sleeperLeagueId)) {
      return true;
    }
    final previous = candidate.previousLeagueId;
    if (previous != null && knownIds.contains(previous)) {
      return true;
    }
    if (knownPreviousIds.contains(candidate.sleeperLeagueId)) {
      return true;
    }
    final expected = normalizeLeagueName(leagueName);
    final actual = normalizeLeagueName(candidate.name);
    return expected.isNotEmpty && actual.isNotEmpty && expected == actual;
  }

  static List<SleeperSeasonRef> mergeSeasonRefs(
    List<SleeperSeasonRef> seasons,
  ) {
    final byYear = <int, SleeperSeasonRef>{};
    for (final season in seasons) {
      final existing = byYear[season.year];
      if (existing == null) {
        byYear[season.year] = season;
        continue;
      }
      if (existing.previousLeagueId == null &&
          season.previousLeagueId != null) {
        byYear[season.year] = season;
      }
    }
    final merged = byYear.values.toList()
      ..sort((a, b) => b.year.compareTo(a.year));
    return merged;
  }

  static ({Set<String> ids, Set<String> previousIds}) collectKnownIds(
    List<SleeperSeasonRef> seasons,
  ) {
    final ids = <String>{};
    final previousIds = <String>{};
    for (final season in seasons) {
      ids.add(season.sleeperLeagueId);
      final previous = season.previousLeagueId;
      if (previous != null) {
        previousIds.add(previous);
      }
    }
    return (ids: ids, previousIds: previousIds);
  }

  static List<String> pickDiscoveryUserIds(
    List<({String? userId, bool isOwner})> users, {
    int limit = 3,
  }) {
    final owners = <String>[];
    final others = <String>[];
    for (final user in users) {
      final id = asSleeperId(user.userId);
      if (id == null) {
        continue;
      }
      if (user.isOwner) {
        owners.add(id);
      } else {
        others.add(id);
      }
    }
    final unique = <String>[];
    for (final id in [...owners, ...others]) {
      if (!unique.contains(id)) {
        unique.add(id);
      }
      if (unique.length >= limit) {
        break;
      }
    }
    return unique;
  }

  /// Simuliert Discovery aus bereits geladenen Liga-Objekten.
  static List<SleeperSeasonRef> discoverFromCatalog({
    required String startId,
    required Map<String, Map<String, Object?>> leaguesById,
    required Map<String, Map<int, List<Map<String, Object?>>>> userLeagues,
    required int? currentNflYear,
  }) {
    final found = <SleeperSeasonRef>[];
    final visited = <String>{};
    String? current = asSleeperId(startId);
    while (current != null && found.length < 15) {
      if (!visited.add(current)) {
        break;
      }
      final league = leaguesById[current];
      if (league == null) {
        break;
      }
      final ref = seasonRefFromLeague(leagueId: current, league: league);
      if (ref != null) {
        found.add(ref);
      }
      current = asSleeperId(league['previous_league_id']);
    }

    var merged = mergeSeasonRefs(found);
    final leagueName = merged.isEmpty ? null : merged.first.name;

    var grew = true;
    var guard = 0;
    while (grew && guard < 15) {
      guard += 1;
      grew = false;
      final scanYears = yearsToScan(
        knownYears: [for (final season in merged) season.year],
        currentNflYear: currentNflYear,
      ).reversed;
      for (final year in scanYears) {
        for (final leaguesByYear in userLeagues.values) {
          final candidates = leaguesByYear[year] ?? const [];
          for (final raw in candidates) {
            final id = asSleeperId(raw['league_id']);
            if (id == null) {
              continue;
            }
            final ref = seasonRefFromLeague(leagueId: id, league: raw);
            if (ref == null) {
              continue;
            }
            final known = collectKnownIds(merged);
            if (leagueBelongsToChain(
              candidate: ref,
              knownIds: known.ids,
              knownPreviousIds: known.previousIds,
              leagueName: leagueName,
            )) {
              final before = merged.length;
              merged = mergeSeasonRefs([...merged, ref]);
              if (merged.length > before) {
                grew = true;
              }
            }
          }
        }
      }
    }

    return merged;
  }
}
