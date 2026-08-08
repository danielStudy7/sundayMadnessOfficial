import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/toilet_bowl_row.dart';

/// Übersetzt PostgREST-Rows der Stats-Views und filtert auf Liga-Manager.
abstract final class StatsMappers {
  static List<GoatRankingRow> goatRanking(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
  ) {
    final result = <GoatRankingRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null || !leagueManagerIds.contains(managerId)) {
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

  static List<LuckIndexRow> luckIndex(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
  ) {
    final result = <LuckIndexRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null || !leagueManagerIds.contains(managerId)) {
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

  static List<ToiletBowlRow> toiletBowl(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
  ) {
    final result = <ToiletBowlRow>[];
    for (final row in rows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null || !leagueManagerIds.contains(managerId)) {
        continue;
      }
      result.add(
        ToiletBowlRow(
          managerId: managerId,
          displayName: (row['display_name'] as String?) ?? 'Unbekannt',
          lastPlaces: asInt(row['last_places']),
          bestFinish: asIntOrNull(row['best_finish']),
          avgFinish: asDoubleOrNull(row['avg_finish']),
        ),
      );
    }
    return result;
  }

  /// Filtert Rivalitäten, bei denen beide Manager zur Liga gehören, und
  /// löst Namen über [nameById] auf.
  static List<RivalryPair> rivalries(
    List<Map<String, dynamic>> rows,
    Set<String> leagueManagerIds,
    Map<String, String> nameById,
  ) {
    final result = <RivalryPair>[];
    for (final row in rows) {
      final a = row['manager_a'] as String?;
      final b = row['manager_b'] as String?;
      if (a == null || b == null) {
        continue;
      }
      if (!leagueManagerIds.contains(a) || !leagueManagerIds.contains(b)) {
        continue;
      }
      result.add(
        RivalryPair(
          managerAId: a,
          managerBId: b,
          managerAName: nameById[a] ?? 'Unbekannt',
          managerBName: nameById[b] ?? 'Unbekannt',
          totalGames: asInt(row['total_games']),
          balance: asInt(row['balance']),
        ),
      );
    }
    return result;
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
