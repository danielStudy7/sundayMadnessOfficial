import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';

/// Übersetzt PostgREST-Rows für Pick'em.
abstract final class PickemMappers {
  static PickemSeasonOption season(Map<String, dynamic> row) {
    return PickemSeasonOption(
      id: row['id'] as String,
      year: asInt(row['year']),
      isComplete: row['is_complete'] as bool? ?? false,
    );
  }

  static PickemLeagueSettings leagueSettings(
    Map<String, dynamic> row, {
    required String leagueId,
  }) {
    final pickTime = _parseTime(row['pickem_pick_deadline_time']);
    final closeTime = _parseTime(row['pickem_close_time']);
    return PickemLeagueSettings(
      leagueId: leagueId,
      pickDeadlineDow: asInt(row['pickem_pick_deadline_dow'], fallback: 4),
      pickDeadlineHour: pickTime.$1,
      pickDeadlineMinute: pickTime.$2,
      closeDow: asInt(row['pickem_close_dow'], fallback: 2),
      closeHour: closeTime.$1,
      closeMinute: closeTime.$2,
    );
  }

  static PickemWeekConfig weekConfig(Map<String, dynamic> row) {
    return PickemWeekConfig(
      seasonId: row['season_id'] as String,
      week: asInt(row['week']),
      pickDeadlineAt: asDateTimeOrNull(row['pick_deadline_at']),
      closesAt: asDateTimeOrNull(row['closes_at']),
      closedAt: asDateTimeOrNull(row['closed_at']),
      isClosed: row['is_closed'] as bool? ?? false,
      hasOpenMatchups: row['has_open_matchups'] as bool? ?? false,
      matchupCount: asInt(row['matchup_count']),
    );
  }

  static PickemOpenMatchup openMatchup(Map<String, dynamic> row) {
    return PickemOpenMatchup(
      matchupId: row['matchup_id'] as String,
      seasonId: row['season_id'] as String,
      leagueId: row['league_id'] as String,
      year: asInt(row['year']),
      week: asInt(row['week']),
      homeManagerId: row['home_manager_id'] as String,
      homeName: (row['home_name'] as String?) ?? 'Unbekannt',
      awayManagerId: row['away_manager_id'] as String,
      awayName: (row['away_name'] as String?) ?? 'Unbekannt',
      hasPicked: row['has_picked'] as bool? ?? false,
      myPick: row['my_pick'] as String?,
      picksOpen: row['picks_open'] as bool? ?? true,
      isFinal: row['is_final'] as bool? ?? false,
      homePoints: asDoubleOrNull(row['home_points']) ?? 0,
      awayPoints: asDoubleOrNull(row['away_points']) ?? 0,
      homePickCount: asInt(row['home_pick_count']),
      awayPickCount: asInt(row['away_pick_count']),
      pickDeadlineAt: asDateTimeOrNull(row['pick_deadline_at']),
      closesAt: asDateTimeOrNull(row['closes_at']),
      closedAt: asDateTimeOrNull(row['closed_at']),
    );
  }

  static PickemStanding standing(Map<String, dynamic> row) {
    return PickemStanding(
      seasonId: row['season_id'] as String,
      managerId: row['manager_id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      picksGraded: asInt(row['picks_graded']),
      correct: asInt(row['correct']),
      accuracyPct: asDoubleOrNull(row['accuracy_pct']),
    );
  }

  static PickemResultRow result({
    required Map<String, dynamic> row,
    required Map<String, String> managerNames,
    required Map<
      String,
      ({String homeId, String homeName, String awayId, String awayName})
    >
    matchups,
  }) {
    final matchupId = row['matchup_id'] as String;
    final predictedId = row['predicted_winner_id'] as String?;
    final actualId = row['actual_winner_id'] as String?;
    final sides = matchups[matchupId];

    return PickemResultRow(
      pickId: row['pick_id'] as String?,
      matchupId: matchupId,
      seasonId: row['season_id'] as String,
      week: asInt(row['week']),
      managerId: row['manager_id'] as String,
      predictedWinnerId: predictedId,
      predictedWinnerName: predictedId == null
          ? null
          : (managerNames[predictedId] ?? 'Unbekannt'),
      actualWinnerId: actualId,
      actualWinnerName: actualId == null
          ? null
          : (managerNames[actualId] ?? 'Unbekannt'),
      homeManagerId: sides?.homeId ?? '',
      homeName: sides?.homeName ?? 'Unbekannt',
      awayManagerId: sides?.awayId ?? '',
      awayName: sides?.awayName ?? 'Unbekannt',
      isCorrect: row['is_correct'] as bool?,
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

  static DateTime? asDateTimeOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value.toLocal();
    }
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal();
    }
    return null;
  }

  /// Postgres `time` kommt als `HH:MM:SS` oder Map.
  static (int, int) _parseTime(Object? value) {
    if (value is String) {
      final parts = value.split(':');
      if (parts.length >= 2) {
        return (int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0);
      }
    }
    return (0, 0);
  }

  static String formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }
}
