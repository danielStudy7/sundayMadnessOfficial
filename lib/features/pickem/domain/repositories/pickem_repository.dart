import 'package:sunday_madness_official/features/pickem/domain/entities/cast_pickem_pick_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/update_pickem_league_settings_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/upsert_pickem_week_config_input.dart';

/// Alle Methoden werfen bei Fehlern eine [PickemFailure].
abstract interface class PickemRepository {
  /// Saisons einer Liga (neueste zuerst).
  Future<List<PickemSeasonOption>> fetchSeasons(String leagueId);

  /// Liga-Standards für Tip-Frist und Abschluss.
  Future<PickemLeagueSettings> fetchLeagueSettings(String leagueId);

  /// Admin: Liga-Standards speichern.
  Future<void> updateLeagueSettings(UpdatePickemLeagueSettingsInput input);

  /// Spieltage einer Saison inkl. Fristen/Status.
  Future<List<PickemWeekConfig>> fetchWeeks(String seasonId);

  /// Admin: absolute Fristen je Spieltag setzen.
  Future<void> upsertWeekConfig(UpsertPickemWeekConfigInput input);

  /// Admin: Spieltag jetzt abschließen (Tipps gesperrt).
  Future<void> closeSpieltag({required String seasonId, required int week});

  /// Matchups eines Spieltags (auch gesperrt/final) für das Tip-Board.
  Future<List<PickemOpenMatchup>> fetchWeekMatchups({
    required String seasonId,
    required int week,
  });

  /// Offene Duelle aus `v_open_matchups` (optional auf Saison gefiltert).
  Future<List<PickemOpenMatchup>> fetchOpenMatchups({
    required String leagueId,
    String? seasonId,
  });

  /// Rangliste aus `v_pickem_standings`, sortiert nach `accuracy_pct`.
  Future<List<PickemStanding>> fetchStandings(String seasonId);

  /// Bewertete Duelle aus `v_pickem_results` für einen Manager,
  /// inklusive nicht getippter Spiele.
  Future<List<PickemResultRow>> fetchResults({
    required String seasonId,
    required String managerId,
  });

  /// Tipp abgeben oder ändern (nur solange Matchup offen).
  Future<void> castPick(CastPickemPickInput input);
}
