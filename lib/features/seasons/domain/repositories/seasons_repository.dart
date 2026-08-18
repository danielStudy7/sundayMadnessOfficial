import 'package:sunday_madness_official/features/seasons/domain/entities/create_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_entry_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_input.dart';

/// Admin-CRUD für Saisons und Teilnehmer. Wirft [SeasonFailure].
abstract interface class SeasonsRepository {
  Future<List<LeagueSeason>> fetchSeasons(String leagueId);

  Future<LeagueSeason> fetchSeason(String seasonId);

  Future<LeagueSeason> createSeason(CreateSeasonInput input);

  Future<void> updateSeason(UpdateSeasonInput input);

  Future<void> deleteSeason(String seasonId);

  Future<List<SeasonParticipant>> fetchParticipants(String seasonId);

  Future<void> addParticipant({
    required String seasonId,
    required String managerId,
  });

  Future<void> removeParticipant({
    required String seasonId,
    required String managerId,
  });

  Future<void> updateParticipant(UpdateSeasonEntryInput input);

  /// Liga-Mitglieder plus Manager mit historischen `season_entries` dieser Liga.
  Future<List<SeasonManagerOption>> fetchEligibleManagers(String leagueId);

  /// Legt einen Manager ohne Login an (`is_active = false`) oder liefert den
  /// bestehenden Eintrag bei gleichem `display_name`.
  Future<SeasonManagerOption> createHistoricalManager(String displayName);

  /// Schreibt W/L/PF/PA und Regular-Season-Rang aus finalen Regular-Season-Matchups.
  Future<void> recomputeStandingsFromMatchups(String seasonId);
}
