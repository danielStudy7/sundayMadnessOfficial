import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';

/// Übersetzt PostgREST-Rows für den Was-wäre-wenn-Rechner.
abstract final class WhatIfMappers {
  static WhatIfSeasonOption season(Map<String, dynamic> row) {
    return WhatIfSeasonOption(
      id: row['id'] as String,
      year: asInt(row['year']),
      isComplete: row['is_complete'] as bool? ?? false,
    );
  }

  static WhatIfManager manager(Map<String, dynamic> row) {
    return WhatIfManager(
      id: row['id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
    );
  }

  static WhatIfSummary summary(Map<String, dynamic> row) {
    return WhatIfSummary(
      seasonId: row['season_id'] as String,
      managerId: row['manager_id'] as String,
      actualWins: asInt(row['actual_wins']),
      actualLosses: asInt(row['actual_losses']),
      actualTies: asInt(row['actual_ties']),
      bestCaseWins: asInt(row['best_case_wins']),
      worstCaseWins: asInt(row['worst_case_wins']),
      avgWinsAllSchedules: asDoubleOrNull(row['avg_wins_all_schedules']),
      winsVsAverage: asDoubleOrNull(row['wins_vs_average']),
    );
  }

  static WhatIfScheduleRow scheduleRow({
    required Map<String, dynamic> row,
    required String scheduleOfName,
    bool isActual = false,
  }) {
    return WhatIfScheduleRow(
      seasonId: row['season_id'] as String,
      managerId: row['manager_id'] as String,
      scheduleOf: row['schedule_of'] as String? ?? row['manager_id'] as String,
      scheduleOfName: scheduleOfName,
      games: asInt(row['games']),
      wins: asInt(row['wins']),
      losses: asInt(row['losses']),
      ties: asInt(row['ties']),
      winPct: asDoubleOrNull(row['win_pct']),
      isActual: isActual,
    );
  }

  /// Synthetische Zeile für die echte Bilanz (hervorgehoben in der Matrix).
  static WhatIfScheduleRow actualRow({
    required WhatIfSummary summary,
    required String managerName,
  }) {
    final games = summary.games;
    final winPct = games == 0
        ? null
        : (summary.actualWins + summary.actualLosses) == 0
            ? null
            : summary.actualWins /
                (summary.actualWins + summary.actualLosses);
    return WhatIfScheduleRow(
      seasonId: summary.seasonId,
      managerId: summary.managerId,
      scheduleOf: summary.managerId,
      scheduleOfName: managerName,
      games: games,
      wins: summary.actualWins,
      losses: summary.actualLosses,
      ties: summary.actualTies,
      winPct: winPct == null ? null : double.parse(winPct.toStringAsFixed(3)),
      isActual: true,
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
}
