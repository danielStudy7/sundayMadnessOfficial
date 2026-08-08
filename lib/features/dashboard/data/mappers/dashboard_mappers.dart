import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';

/// Übersetzt PostgREST-Rows und sortiert Standings für das Dashboard.
abstract final class DashboardMappers {
  /// `season_entries`-Zeile mit eingebettetem `managers`.
  static StandingRow standingRow(Map<String, dynamic> row) {
    final manager = row['managers'];
    final managerMap =
        manager is Map ? Map<String, dynamic>.from(manager) : null;

    return StandingRow(
      managerId: row['manager_id'] as String,
      displayName: (managerMap?['display_name'] as String?) ?? 'Unbekannt',
      wins: asInt(row['wins']),
      losses: asInt(row['losses']),
      ties: asInt(row['ties']),
      pointsFor: asDouble(row['points_for']),
      pointsAgainst: asDouble(row['points_against']),
      madePlayoffs: (row['made_playoffs'] as bool?) ?? false,
      regularSeasonRank: asIntOrNull(row['regular_season_rank']),
      finalRank: asIntOrNull(row['final_rank']),
    );
  }

  /// Sortiert nach `regular_season_rank` ASC (nulls last), sonst Record
  /// (Wins desc, dann Points-For desc).
  static List<StandingRow> sortStandings(List<StandingRow> rows) {
    final sorted = List<StandingRow>.of(rows);
    sorted.sort(_compareStandings);
    return sorted;
  }

  static int _compareStandings(StandingRow a, StandingRow b) {
    final rankA = a.regularSeasonRank;
    final rankB = b.regularSeasonRank;
    if (rankA != null && rankB != null) {
      return rankA.compareTo(rankB);
    }
    if (rankA != null) {
      return -1;
    }
    if (rankB != null) {
      return 1;
    }

    final winsCmp = b.wins.compareTo(a.wins);
    if (winsCmp != 0) {
      return winsCmp;
    }
    return b.pointsFor.compareTo(a.pointsFor);
  }

  /// Höchster PPG unter den Liga-Managern; bei Gleichstand alphabetisch.
  static DashboardHighlight? topScorerFromStats(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
  ) {
    DashboardHighlight? best;
    double? bestPpg;

    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null || !leagueManagerIds.contains(managerId)) {
        continue;
      }
      final ppg = asDoubleOrNull(row['ppg']);
      if (ppg == null) {
        continue;
      }
      final name = (row['display_name'] as String?) ?? 'Unbekannt';
      if (bestPpg == null ||
          ppg > bestPpg ||
          (ppg == bestPpg &&
              name.toLowerCase().compareTo(best!.displayName.toLowerCase()) <
                  0)) {
        bestPpg = ppg;
        best = DashboardHighlight(
          managerId: managerId,
          displayName: name,
          value: ppg,
          valueLabel: 'PPG',
        );
      }
    }
    return best;
  }

  /// Platz 1 der View-Reihenfolge, gefiltert auf Liga-Manager.
  static DashboardHighlight? goatFromRanking(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
  ) {
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null || !leagueManagerIds.contains(managerId)) {
        continue;
      }
      return DashboardHighlight(
        managerId: managerId,
        displayName: (row['display_name'] as String?) ?? 'Unbekannt',
        value: asDoubleOrNull(row['goat_score']),
        valueLabel: 'Score',
      );
    }
    return null;
  }

  /// Höchste Points-For in einer Saison-Tabelle.
  static DashboardHighlight? seasonTopScorerFromStandings(
    List<StandingRow> standings,
  ) {
    if (standings.isEmpty) {
      return null;
    }
    StandingRow? best;
    for (final row in standings) {
      if (best == null ||
          row.pointsFor > best.pointsFor ||
          (row.pointsFor == best.pointsFor &&
              row.displayName
                      .toLowerCase()
                      .compareTo(best.displayName.toLowerCase()) <
                  0)) {
        best = row;
      }
    }
    return DashboardHighlight(
      managerId: best!.managerId,
      displayName: best.displayName,
      value: best.pointsFor,
      valueLabel: 'PF',
    );
  }

  static DashboardHighlight? championHighlight({
    required String? managerId,
    required String? displayName,
  }) {
    if (managerId == null || displayName == null) {
      return null;
    }
    return DashboardHighlight(
      managerId: managerId,
      displayName: displayName,
    );
  }

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  static int? asIntOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return null;
  }

  static double asDouble(Object? value) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return 0;
  }

  static double? asDoubleOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return null;
  }
}
