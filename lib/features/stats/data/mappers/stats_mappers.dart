import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';

/// Übersetzt PostgREST-Rows der liga-genauen Stats-Views.
///
/// Die Views (`v_league_goat_ranking`, …) tragen `league_id` und werden
/// bereits in der Abfrage auf die Liga eingegrenzt — hier wird nicht mehr
/// nachgefiltert.
abstract final class StatsMappers {
  static List<GoatRankingRow> goatRanking(List<Map<String, dynamic>> rows) {
    final result = <GoatRankingRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null) {
        continue;
      }
      result.add(
        GoatRankingRow(
          managerId: managerId,
          displayName: (row['display_name'] as String?) ?? 'Unbekannt',
          championships: asInt(row['championships']),
          playoffAppearances: asInt(row['playoff_appearances']),
          goatScore: asDouble(row['goat_score']),
          winPct: asDoubleOrNull(row['win_pct']),
          ppg: asDoubleOrNull(row['ppg']),
        ),
      );
    }
    return result;
  }

  static List<LuckIndexRow> luckIndex(List<Map<String, dynamic>> rows) {
    final result = <LuckIndexRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null) {
        continue;
      }
      result.add(
        LuckIndexRow(
          managerId: managerId,
          displayName: (row['display_name'] as String?) ?? 'Unbekannt',
          luck: asDouble(row['luck']),
          actualWinPct: asDoubleOrNull(row['actual_win_pct']),
          expectedWinPct: asDoubleOrNull(row['expected_win_pct']),
        ),
      );
    }
    return result;
  }

  /// Karriere-Werte je Manager, alphabetisch nach Anzeigename sortiert.
  static List<AllTimeStatsRow> allTime(List<Map<String, dynamic>> rows) {
    final result = <AllTimeStatsRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null) {
        continue;
      }
      result.add(
        AllTimeStatsRow(
          managerId: managerId,
          displayName: (row['display_name'] as String?) ?? 'Unbekannt',
          seasons: asInt(row['seasons']),
          totalPf: asDouble(row['total_pf']),
          totalPa: asDouble(row['total_pa']),
          wins: asInt(row['wins']),
          losses: asInt(row['losses']),
          ties: asInt(row['ties']),
          games: asInt(row['games']),
          playoffAppearances: asInt(row['playoff_appearances']),
          ppg: asDoubleOrNull(row['ppg']),
          papg: asDoubleOrNull(row['papg']),
          winPct: asDoubleOrNull(row['win_pct']),
        ),
      );
    }
    result.sort((a, b) => compareNames(a.displayName, b.displayName));
    return result;
  }

  /// Rivalitäten inkl. der beiden Manager-Namen aus der View.
  static List<RivalryPair> rivalries(List<Map<String, dynamic>> rows) {
    final result = <RivalryPair>[];
    for (final row in rows) {
      final a = row['manager_a'] as String?;
      final b = row['manager_b'] as String?;
      if (a == null || b == null) {
        continue;
      }
      result.add(
        RivalryPair(
          managerAId: a,
          managerBId: b,
          managerAName: (row['manager_a_name'] as String?) ?? 'Unbekannt',
          managerBName: (row['manager_b_name'] as String?) ?? 'Unbekannt',
          totalGames: asInt(row['total_games']),
          balance: asInt(row['balance']),
        ),
      );
    }
    return result;
  }

  /// Sortiert case-insensitiv; Umlaute landen bei ihrem Grundvokal statt
  /// hinter `z`, wie es die Code-Point-Reihenfolge sonst täte.
  static int compareNames(String a, String b) {
    final byKey = _sortKey(a).compareTo(_sortKey(b));
    return byKey != 0 ? byKey : a.compareTo(b);
  }

  static String _sortKey(String name) {
    var key = name.toLowerCase();
    for (final entry in _umlautFoldings.entries) {
      key = key.replaceAll(entry.key, entry.value);
    }
    return key;
  }

  static const _umlautFoldings = {
    'ä': 'a',
    'ö': 'o',
    'ü': 'u',
    'ß': 'ss',
  };

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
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
