import 'package:sunday_madness_official/features/manager/domain/entities/career_rank_point.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_all_time_stats.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_info.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/trophy_room.dart';

/// Übersetzt PostgREST-Rows für das Manager-Profil.
abstract final class ManagerMappers {
  static ManagerInfo info(Map<String, dynamic> row) {
    final status = row['status'] as String?;
    final isActive = row['is_active'] as bool?;
    return ManagerInfo(
      id: row['id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      fullName: row['full_name'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      status: status ??
          ((isActive == false) ? 'ausgetreten' : 'active'),
    );
  }

  static TrophyRoom trophyRoom(Map<String, dynamic>? row) {
    if (row == null) {
      return TrophyRoom.empty;
    }
    return TrophyRoom(
      championships: asInt(row['championships']),
      runnerUps: asInt(row['runner_ups']),
      toiletBowls: asInt(row['toilet_bowls']),
      regularSeasonTitles: asInt(row['regular_season_titles']),
    );
  }

  static ManagerAllTimeStats allTimeStats(Map<String, dynamic>? row) {
    if (row == null) {
      return ManagerAllTimeStats.empty;
    }
    return ManagerAllTimeStats(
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
    );
  }

  /// `season_entries` mit eingebettetem `seasons(year)`; null-Ranks entfallen.
  static List<CareerRankPoint> careerRanks(List<Map<String, dynamic>> rows) {
    final points = <CareerRankPoint>[];
    for (final row in rows) {
      final rank = asIntOrNull(row['final_rank']);
      if (rank == null || rank <= 0) {
        continue;
      }
      final seasons = row['seasons'];
      final seasonsMap =
          seasons is Map ? Map<String, dynamic>.from(seasons) : null;
      final year = asIntOrNull(seasonsMap?['year']);
      if (year == null) {
        continue;
      }
      points.add(CareerRankPoint(year: year, finalRank: rank));
    }
    points.sort((a, b) => a.year.compareTo(b.year));
    return List<CareerRankPoint>.unmodifiable(points);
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
