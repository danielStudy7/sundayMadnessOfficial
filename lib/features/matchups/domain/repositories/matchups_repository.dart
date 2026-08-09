import 'package:sunday_madness_official/features/matchups/domain/entities/cast_matchup_pick_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/create_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/finalize_matchup_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/update_spieltag_input.dart';

/// Alle Methoden werfen bei Fehlern eine [MatchupFailure].
abstract interface class MatchupsRepository {
  /// Saisons einer Liga (neueste zuerst).
  Future<List<MatchupSeasonOption>> fetchSeasons(String leagueId);

  /// Vorhandene Wochen einer Saison (aufsteigend).
  Future<List<int>> fetchWeeks(String seasonId);

  /// Matchups einer Woche inkl. Manager-Namen.
  Future<List<SpieltagMatchup>> fetchMatchupsForWeek({
    required String seasonId,
    required int week,
  });

  /// Einzelnes Matchup inkl. Liga-ID.
  Future<SpieltagMatchup> fetchMatchup(String matchupId);

  /// Manager mit Season-Entry (für Spieltag-Paarung).
  Future<List<MatchupManagerOption>> fetchSeasonManagers(String seasonId);

  /// Legt Paarungen eines neuen Spieltags an (`is_final = false`).
  /// Teilpaarungen sind erlaubt (nicht alle Manager müssen vorkommen).
  Future<void> createSpieltag(CreateSpieltagInput input);

  /// Aktualisiert Paarungen eines bestehenden Spieltags.
  /// Gleiche Home/Away-Paare bleiben erhalten; fehlende werden gelöscht,
  /// neue eingefügt.
  Future<void> updateSpieltag(UpdateSpieltagInput input);

  /// Punkte setzen und Matchup finalisieren.
  Future<void> finalizeMatchup(FinalizeMatchupInput input);

  /// Einzelnes Matchup löschen (Admin).
  Future<void> deleteMatchup(String matchupId);

  /// Alle Matchups einer Woche löschen (Admin).
  Future<void> deleteSpieltag({
    required String seasonId,
    required int week,
  });

  /// Community- und Eigen-Tipp.
  Future<MatchupPickSummary> fetchPickSummary({
    required String matchupId,
    required String homeManagerId,
    required String awayManagerId,
    String? currentManagerId,
  });

  /// Tipp abgeben oder ändern (nur offene Matchups).
  Future<void> castPick(CastMatchupPickInput input);

  /// Rivalitäts-/H2H-Snapshot aus Sicht Home vs Away.
  Future<MatchupRivalrySnapshot?> fetchRivalrySnapshot({
    required String matchupId,
    required String leagueId,
    required String homeManagerId,
    required String awayManagerId,
  });
}
