import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';

/// Alle Methoden werfen bei Fehlern eine [WhatIfFailure].
abstract interface class WhatIfRepository {
  /// Saisons einer Liga (neueste zuerst).
  Future<List<WhatIfSeasonOption>> fetchSeasons(String leagueId);

  /// Manager mit Season-Eintrag in der gewählten Saison.
  Future<List<WhatIfManager>> fetchManagers(String seasonId);

  /// Ob die Saison mindestens ein finales Regular-Season-Matchup hat.
  Future<bool> hasFinalMatchups(String seasonId);

  /// Zusammenfassung aus `v_what_if_summary` für einen Manager.
  Future<WhatIfSummary?> fetchSummary({
    required String seasonId,
    required String managerId,
  });

  /// Matrix aus `v_what_if_schedule` inkl. Manager-Namen, sortiert nach Siegen.
  Future<List<WhatIfScheduleRow>> fetchScheduleMatrix({
    required String seasonId,
    required String managerId,
  });
}
