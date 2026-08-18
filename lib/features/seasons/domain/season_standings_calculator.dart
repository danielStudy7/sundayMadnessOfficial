import 'package:sunday_madness_official/features/seasons/domain/entities/season_matchup_result.dart';

/// Aggregierte Regular-Season-Bilanz eines Managers.
class ManagerStandingTotals {
  ManagerStandingTotals({
    this.wins = 0,
    this.losses = 0,
    this.ties = 0,
    this.pointsFor = 0,
    this.pointsAgainst = 0,
  });

  int wins;
  int losses;
  int ties;
  double pointsFor;
  double pointsAgainst;
}

/// Reine Tabellen-Logik: nur finale Regular-Season-Matchups (kein Playoff/Consolation).
abstract final class SeasonStandingsCalculator {
  static Map<String, ManagerStandingTotals> aggregate({
    required Iterable<String> managerIds,
    required Iterable<SeasonMatchupResult> matchups,
  }) {
    final totals = <String, ManagerStandingTotals>{
      for (final id in managerIds) id: ManagerStandingTotals(),
    };

    for (final matchup in matchups) {
      if (!matchup.countsForStandings) {
        continue;
      }
      final home = totals[matchup.homeManagerId];
      final away = totals[matchup.awayManagerId];
      if (home == null || away == null) {
        continue;
      }

      home.pointsFor += matchup.homePoints;
      home.pointsAgainst += matchup.awayPoints;
      away.pointsFor += matchup.awayPoints;
      away.pointsAgainst += matchup.homePoints;

      if (matchup.homePoints > matchup.awayPoints) {
        home.wins++;
        away.losses++;
      } else if (matchup.awayPoints > matchup.homePoints) {
        away.wins++;
        home.losses++;
      } else {
        home.ties++;
        away.ties++;
      }
    }

    return totals;
  }

  /// Rang 1 = meiste Wins, bei Gleichstand höhere Points-For.
  static Map<String, int> ranksByWinsThenPf(
    Map<String, ManagerStandingTotals> totals,
  ) {
    final ids = totals.keys.toList(growable: false)
      ..sort((a, b) {
        final left = totals[a]!;
        final right = totals[b]!;
        final winsCmp = right.wins.compareTo(left.wins);
        if (winsCmp != 0) {
          return winsCmp;
        }
        return right.pointsFor.compareTo(left.pointsFor);
      });

    return {
      for (var i = 0; i < ids.length; i++) ids[i]: i + 1,
    };
  }
}
