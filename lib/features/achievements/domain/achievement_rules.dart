/// Reine Vergabe-Regeln für Auto-Achievements.
class AchievementSeasonSnapshot {
  const AchievementSeasonSnapshot({
    required this.seasonId,
    required this.leagueId,
    required this.isComplete,
    required this.regularSeasonGames,
    required this.numTeams,
    required this.entries,
    required this.matchups,
    this.championId,
    this.runnerUpId,
    this.toiletBowlId,
  });

  final String seasonId;
  final String leagueId;
  final bool isComplete;
  final int regularSeasonGames;
  final int numTeams;
  final String? championId;
  final String? runnerUpId;
  final String? toiletBowlId;
  final List<AchievementSeasonEntry> entries;
  final List<AchievementMatchup> matchups;
}

class AchievementSeasonEntry {
  const AchievementSeasonEntry({
    required this.managerId,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.pointsFor,
    required this.madePlayoffs,
    this.finalRank,
  });

  final String managerId;
  final int wins;
  final int losses;
  final int ties;
  final double pointsFor;
  final bool madePlayoffs;
  final int? finalRank;

  int get gamesPlayed => wins + losses + ties;
}

class AchievementMatchup {
  const AchievementMatchup({
    required this.week,
    required this.homeManagerId,
    required this.awayManagerId,
    required this.homePoints,
    required this.awayPoints,
    required this.isFinal,
    required this.isPlayoff,
    required this.isConsolation,
  });

  final int week;
  final String homeManagerId;
  final String awayManagerId;
  final double homePoints;
  final double awayPoints;
  final bool isFinal;
  final bool isPlayoff;
  final bool isConsolation;

  bool get countsForRegularSeason => isFinal && !isPlayoff && !isConsolation;
}

class AchievementAward {
  const AchievementAward({
    required this.managerId,
    required this.code,
    this.seasonId,
  });

  final String managerId;
  final String code;
  final String? seasonId;

  @override
  bool operator ==(Object other) {
    return other is AchievementAward &&
        other.managerId == managerId &&
        other.code == code &&
        other.seasonId == seasonId;
  }

  @override
  int get hashCode => Object.hash(managerId, code, seasonId);
}

class CareerAchievementInput {
  const CareerAchievementInput({
    required this.leagueId,
    required this.titlesByManager,
    required this.runnerUpsByManager,
    required this.goatManagerIds,
  });

  final String leagueId;
  final Map<String, int> titlesByManager;
  final Map<String, int> runnerUpsByManager;
  final List<String> goatManagerIds;
}

abstract final class AchievementRules {
  static List<AchievementAward> seasonAwards(AchievementSeasonSnapshot season) {
    if (!season.isComplete) {
      return const [];
    }

    final awards = <AchievementAward>[
      ..._champion(season),
      ..._sacko(season),
      ..._perfectSeason(season),
      ..._highestWeek(season),
      ..._luckyDevil(season),
      ..._comebackKing(season),
    ];
    return _unique(awards);
  }

  static List<AchievementAward> careerAwards(CareerAchievementInput input) {
    final awards = <AchievementAward>[];
    for (final managerId in input.goatManagerIds) {
      awards.add(AchievementAward(managerId: managerId, code: 'goat'));
    }
    final managerIds = {
      ...input.titlesByManager.keys,
      ...input.runnerUpsByManager.keys,
    };
    for (final managerId in managerIds) {
      final titles = input.titlesByManager[managerId] ?? 0;
      final runnerUps = input.runnerUpsByManager[managerId] ?? 0;
      if (runnerUps >= 2 && titles == 0) {
        awards.add(AchievementAward(managerId: managerId, code: 'bridesmaid'));
      }
    }
    return _unique(awards);
  }

  static List<AchievementAward> _champion(AchievementSeasonSnapshot season) {
    final ids = <String>{};
    if (season.championId != null && season.championId!.isNotEmpty) {
      ids.add(season.championId!);
    }
    for (final entry in season.entries) {
      if (entry.finalRank == 1) {
        ids.add(entry.managerId);
      }
    }
    return [
      for (final id in ids)
        AchievementAward(
          managerId: id,
          code: 'champion',
          seasonId: season.seasonId,
        ),
    ];
  }

  static List<AchievementAward> _sacko(AchievementSeasonSnapshot season) {
    final ids = <String>{};
    if (season.toiletBowlId != null && season.toiletBowlId!.isNotEmpty) {
      ids.add(season.toiletBowlId!);
    }
    for (final entry in season.entries) {
      if (entry.finalRank != null && entry.finalRank == season.numTeams) {
        ids.add(entry.managerId);
      }
    }
    return [
      for (final id in ids)
        AchievementAward(
          managerId: id,
          code: 'sacko',
          seasonId: season.seasonId,
        ),
    ];
  }

  static List<AchievementAward> _perfectSeason(
    AchievementSeasonSnapshot season,
  ) {
    return [
      for (final entry in season.entries)
        if (entry.losses == 0 &&
            entry.gamesPlayed >= season.regularSeasonGames &&
            season.regularSeasonGames > 0)
          AchievementAward(
            managerId: entry.managerId,
            code: 'perfect_regular',
            seasonId: season.seasonId,
          ),
    ];
  }

  static List<AchievementAward> _highestWeek(AchievementSeasonSnapshot season) {
    final scores = <({String managerId, double score})>[];
    for (final matchup in season.matchups) {
      if (!matchup.isFinal) {
        continue;
      }
      scores.add((managerId: matchup.homeManagerId, score: matchup.homePoints));
      scores.add((managerId: matchup.awayManagerId, score: matchup.awayPoints));
    }
    if (scores.isEmpty) {
      return const [];
    }
    var max = scores.first.score;
    for (final row in scores) {
      if (row.score > max) {
        max = row.score;
      }
    }
    final ids = {
      for (final row in scores)
        if (row.score == max) row.managerId,
    };
    return [
      for (final id in ids)
        AchievementAward(
          managerId: id,
          code: 'highest_week',
          seasonId: season.seasonId,
        ),
    ];
  }

  static List<AchievementAward> _luckyDevil(AchievementSeasonSnapshot season) {
    final luck = seasonLuck(season);
    if (luck.isEmpty) {
      return const [];
    }
    var max = luck.values.first;
    for (final value in luck.values) {
      if (value > max) {
        max = value;
      }
    }
    return [
      for (final entry in luck.entries)
        if (entry.value == max)
          AchievementAward(
            managerId: entry.key,
            code: 'lucky_devil',
            seasonId: season.seasonId,
          ),
    ];
  }

  /// All-Play-Luck einer Saison: reale Win-% minus erwartete Win-%.
  static Map<String, double> seasonLuck(AchievementSeasonSnapshot season) {
    final weekly = <int, Map<String, double>>{};
    for (final matchup in season.matchups) {
      if (!matchup.countsForRegularSeason) {
        continue;
      }
      weekly.putIfAbsent(matchup.week, () => {});
      weekly[matchup.week]![matchup.homeManagerId] = matchup.homePoints;
      weekly[matchup.week]![matchup.awayManagerId] = matchup.awayPoints;
    }
    if (weekly.isEmpty) {
      return const {};
    }

    final beat = <String, int>{};
    final opponents = <String, int>{};
    for (final scores in weekly.values) {
      for (final a in scores.entries) {
        for (final b in scores.entries) {
          if (a.key == b.key) {
            continue;
          }
          opponents[a.key] = (opponents[a.key] ?? 0) + 1;
          if (a.value > b.value) {
            beat[a.key] = (beat[a.key] ?? 0) + 1;
          }
        }
      }
    }

    final luck = <String, double>{};
    for (final entry in season.entries) {
      final games = entry.wins + entry.losses;
      final opp = opponents[entry.managerId] ?? 0;
      if (games == 0 || opp == 0) {
        continue;
      }
      final actual = entry.wins / games;
      final expected = (beat[entry.managerId] ?? 0) / opp;
      luck[entry.managerId] = actual - expected;
    }
    return luck;
  }

  static List<AchievementAward> _comebackKing(
    AchievementSeasonSnapshot season,
  ) {
    if (season.matchups.where((m) => m.countsForRegularSeason).isEmpty) {
      return const [];
    }
    final checkpoint = (season.regularSeasonGames / 3).ceil().clamp(
      1,
      season.regularSeasonGames,
    );
    final table = _standingsAfterWeek(season, checkpoint);
    if (table.isEmpty) {
      return const [];
    }
    final half = (table.length / 2).ceil();
    final bottom = table.skip(table.length - half).map((row) => row.managerId);
    final bottomSet = bottom.toSet();
    return [
      for (final entry in season.entries)
        if (entry.madePlayoffs && bottomSet.contains(entry.managerId))
          AchievementAward(
            managerId: entry.managerId,
            code: 'comeback_king',
            seasonId: season.seasonId,
          ),
    ];
  }

  static List<({String managerId, int wins, double pointsFor})>
  _standingsAfterWeek(AchievementSeasonSnapshot season, int week) {
    final wins = {for (final entry in season.entries) entry.managerId: 0};
    final points = {for (final entry in season.entries) entry.managerId: 0.0};
    for (final matchup in season.matchups) {
      if (!matchup.countsForRegularSeason || matchup.week > week) {
        continue;
      }
      points[matchup.homeManagerId] =
          (points[matchup.homeManagerId] ?? 0) + matchup.homePoints;
      points[matchup.awayManagerId] =
          (points[matchup.awayManagerId] ?? 0) + matchup.awayPoints;
      if (matchup.homePoints > matchup.awayPoints) {
        wins[matchup.homeManagerId] = (wins[matchup.homeManagerId] ?? 0) + 1;
      } else if (matchup.awayPoints > matchup.homePoints) {
        wins[matchup.awayManagerId] = (wins[matchup.awayManagerId] ?? 0) + 1;
      }
    }
    final rows =
        [
          for (final id in wins.keys)
            (managerId: id, wins: wins[id] ?? 0, pointsFor: points[id] ?? 0),
        ]..sort((a, b) {
          final byWins = b.wins.compareTo(a.wins);
          if (byWins != 0) {
            return byWins;
          }
          return b.pointsFor.compareTo(a.pointsFor);
        });
    return rows;
  }

  static List<AchievementAward> _unique(List<AchievementAward> awards) {
    final seen = <AchievementAward>{};
    return [
      for (final award in awards)
        if (seen.add(award)) award,
    ];
  }
}
