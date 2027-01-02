import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';

/// Übersetzt PostgREST-Rows für Rivalen-Banner und Fakt des Tages.
abstract final class InteractionsMappers {
  static RivalryBannerInfo fromBannerRow(
    Map<String, dynamic> row, {
    String? opponentAvatarUrl,
  }) {
    return RivalryBannerInfo(
      managerId: row['manager_id'] as String,
      opponentId: row['opponent_id'] as String,
      opponentName: (row['opponent_name'] as String?) ?? 'Unbekannt',
      opponentAvatarUrl: opponentAvatarUrl,
      wins: asInt(row['h2h_wins']),
      losses: asInt(row['h2h_losses']),
      ties: asInt(row['h2h_ties']),
      games: asInt(row['h2h_games']),
      avgPf: asDoubleOrNull(row['avg_pf']),
      avgPa: asDoubleOrNull(row['avg_pa']),
      lastMeetingWeek: asIntOrNull(row['last_meeting_week']),
      lastMeetingYear: asIntOrNull(row['last_meeting_year']),
      lastPf: asDoubleOrNull(row['last_pf']),
      lastPa: asDoubleOrNull(row['last_pa']),
      upcomingWeek: asIntOrNull(row['week']),
      isUpcomingDuel: true,
    );
  }

  static RivalryBannerInfo fromRivalFallback({
    required String managerId,
    required String opponentId,
    required String opponentName,
    String? opponentAvatarUrl,
    required Map<String, dynamic>? h2hRow,
    int? lastMeetingWeek,
    int? lastMeetingYear,
    double? lastPf,
    double? lastPa,
  }) {
    return RivalryBannerInfo(
      managerId: managerId,
      opponentId: opponentId,
      opponentName: opponentName,
      opponentAvatarUrl: opponentAvatarUrl,
      wins: asInt(h2hRow?['wins']),
      losses: asInt(h2hRow?['losses']),
      ties: asInt(h2hRow?['ties']),
      games: asInt(h2hRow?['games']),
      avgPf: asDoubleOrNull(h2hRow?['avg_pf']),
      avgPa: asDoubleOrNull(h2hRow?['avg_pa']),
      lastMeetingWeek: lastMeetingWeek,
      lastMeetingYear: lastMeetingYear,
      lastPf: lastPf,
      lastPa: lastPa,
      isUpcomingDuel: false,
    );
  }

  static DailyLeagueFact fact(Map<String, dynamic> row) {
    return DailyLeagueFact(
      category: (row['category'] as String?) ?? 'fact',
      fact: (row['fact'] as String?) ?? '',
      managerId: row['manager_id'] as String?,
      year: asIntOrNull(row['year']),
    );
  }

  static int asInt(Object? value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return fallback;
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
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }
}
