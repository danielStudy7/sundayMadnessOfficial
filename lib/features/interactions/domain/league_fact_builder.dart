import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/league_fact_snapshot.dart';

/// Baut Funfacts aus Ligadaten. Keine externen Trivia-Dienste.
abstract final class LeagueFactBuilder {
  static const int minTitlesForRecord = 2;

  static List<DailyLeagueFact> build(LeagueFactSnapshot snapshot) {
    final facts = <DailyLeagueFact>[
      ..._weeklyHigh(snapshot),
      ..._blowout(snapshot),
      ..._nailbiter(snapshot),
      ..._seasonHigh(snapshot),
      ..._titles(snapshot),
    ];
    return [
      for (final fact in facts)
        if (fact.fact.trim().isNotEmpty) fact,
    ];
  }

  /// Fallback aus bereits geladenen Dashboard-Highlights.
  static List<DailyLeagueFact> fromDashboard(LeagueDashboard dashboard) {
    final facts = <DailyLeagueFact>[];
    final champion = dashboard.seasonChampion;
    if (champion != null && dashboard.seasonYear != null) {
      facts.add(
        DailyLeagueFact(
          category: 'champion',
          managerId: champion.managerId,
          year: dashboard.seasonYear,
          fact:
              '${champion.displayName} ist Champion der Saison ${dashboard.seasonYear}.',
        ),
      );
    }
    final top = dashboard.seasonTopScorer;
    if (top != null && dashboard.seasonYear != null) {
      final value = top.value;
      facts.add(
        DailyLeagueFact(
          category: 'season_top',
          managerId: top.managerId,
          year: dashboard.seasonYear,
          fact: value == null
              ? '${top.displayName} führt die Saison ${dashboard.seasonYear} nach Punkten an.'
              : '${top.displayName} führt die Saison ${dashboard.seasonYear} mit ${PointsFormat.formatDe(value)} Punkten an.',
        ),
      );
    }
    final goat = dashboard.goat;
    if (goat != null) {
      facts.add(
        DailyLeagueFact(
          category: 'goat',
          managerId: goat.managerId,
          fact: '${goat.displayName} liegt im GOAT-Ranking vorn.',
        ),
      );
    }
    final allTime = dashboard.allTimeTopScorer;
    if (allTime != null) {
      facts.add(
        DailyLeagueFact(
          category: 'all_time_top',
          managerId: allTime.managerId,
          fact: '${allTime.displayName} ist Top-Scorer der Ligageschichte.',
        ),
      );
    }
    return facts;
  }

  static DailyLeagueFact? pick(
    List<DailyLeagueFact> facts, {
    required int seed,
  }) {
    if (facts.isEmpty) {
      return null;
    }
    return facts[seed.abs() % facts.length];
  }

  static List<DailyLeagueFact> _weeklyHigh(LeagueFactSnapshot snapshot) {
    if (snapshot.weeklyScores.isEmpty) {
      return const [];
    }
    var max = snapshot.weeklyScores.first.score;
    for (final row in snapshot.weeklyScores) {
      if (row.score > max) {
        max = row.score;
      }
    }
    return [
      for (final row in snapshot.weeklyScores)
        if (row.score == max)
          DailyLeagueFact(
            category: 'weekly_high',
            managerId: row.managerId,
            year: row.year,
            fact:
                '${_name(snapshot, row.managerId)} hält den Wochenrekord: ${PointsFormat.formatDe(row.score)} Punkte in Woche ${row.week} (${row.year}).',
          ),
    ];
  }

  static List<DailyLeagueFact> _blowout(LeagueFactSnapshot snapshot) {
    final decided = [
      for (final matchup in snapshot.matchups)
        if (matchup.homePoints != matchup.awayPoints) matchup,
    ];
    if (decided.isEmpty) {
      return const [];
    }
    double marginOf(LeagueFactMatchup matchup) =>
        (matchup.homePoints - matchup.awayPoints).abs();
    var max = marginOf(decided.first);
    for (final matchup in decided) {
      final margin = marginOf(matchup);
      if (margin > max) {
        max = margin;
      }
    }
    return [
      for (final matchup in decided)
        if (marginOf(matchup) == max)
          DailyLeagueFact(
            category: 'blowout',
            managerId: _winnerId(matchup),
            year: matchup.year,
            fact:
                '${_name(snapshot, _winnerId(matchup))} gewann in Woche ${matchup.week} ${matchup.year} mit ${PointsFormat.formatDe(max)} Punkten Vorsprung – Ligarekord.',
          ),
    ];
  }

  static List<DailyLeagueFact> _nailbiter(LeagueFactSnapshot snapshot) {
    final decided = [
      for (final matchup in snapshot.matchups)
        if (matchup.homePoints != matchup.awayPoints) matchup,
    ];
    if (decided.isEmpty) {
      return const [];
    }
    double marginOf(LeagueFactMatchup matchup) =>
        (matchup.homePoints - matchup.awayPoints).abs();
    var min = marginOf(decided.first);
    for (final matchup in decided) {
      final margin = marginOf(matchup);
      if (margin < min) {
        min = margin;
      }
    }
    return [
      for (final matchup in decided)
        if (marginOf(matchup) == min)
          DailyLeagueFact(
            category: 'nailbiter',
            managerId: _winnerId(matchup),
            year: matchup.year,
            fact:
                'Nur ${PointsFormat.formatDe(min)} Punkte trennten ${_name(snapshot, _winnerId(matchup))} vom Gegner in Woche ${matchup.week} ${matchup.year}.',
          ),
    ];
  }

  static List<DailyLeagueFact> _seasonHigh(LeagueFactSnapshot snapshot) {
    if (snapshot.seasonPoints.isEmpty) {
      return const [];
    }
    var max = snapshot.seasonPoints.first.pointsFor;
    for (final row in snapshot.seasonPoints) {
      if (row.pointsFor > max) {
        max = row.pointsFor;
      }
    }
    return [
      for (final row in snapshot.seasonPoints)
        if (row.pointsFor == max)
          DailyLeagueFact(
            category: 'season_high',
            managerId: row.managerId,
            year: row.year,
            fact:
                '${_name(snapshot, row.managerId)} sammelte ${PointsFormat.formatDe(row.pointsFor)} Punkte in ${row.year} – die stärkste Saison der Ligageschichte.',
          ),
    ];
  }

  static List<DailyLeagueFact> _titles(LeagueFactSnapshot snapshot) {
    final counts = <String, int>{};
    for (final season in snapshot.seasons) {
      if (!season.isComplete) {
        continue;
      }
      final championId = season.championId;
      if (championId == null || championId.isEmpty) {
        continue;
      }
      counts[championId] = (counts[championId] ?? 0) + 1;
    }
    if (counts.isEmpty) {
      return const [];
    }
    var max = 0;
    for (final count in counts.values) {
      if (count > max) {
        max = count;
      }
    }
    if (max < minTitlesForRecord) {
      return const [];
    }
    final leaders = [
      for (final entry in counts.entries)
        if (entry.value == max) entry.key,
    ]..sort();
    if (leaders.length == 1) {
      final id = leaders.first;
      return [
        DailyLeagueFact(
          category: 'titles',
          managerId: id,
          fact: '${_name(snapshot, id)} ist Rekordmeister mit $max Titeln.',
        ),
      ];
    }
    final names = [for (final id in leaders) _name(snapshot, id)].join(', ');
    return [
      DailyLeagueFact(
        category: 'titles',
        fact: '$names teilen sich die Titelwertung mit je $max Titeln.',
      ),
    ];
  }

  static String _winnerId(LeagueFactMatchup matchup) {
    return matchup.homePoints > matchup.awayPoints
        ? matchup.homeManagerId
        : matchup.awayManagerId;
  }

  static String _name(LeagueFactSnapshot snapshot, String managerId) {
    return snapshot.managerNames[managerId] ?? 'Unbekannt';
  }
}
