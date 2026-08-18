import 'package:sunday_madness_official/features/seasons/domain/entities/create_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_entry_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/domain/repositories/seasons_repository.dart';

/// In-Memory-Stand-in für [SeasonsRepository].
class FakeSeasonsRepository implements SeasonsRepository {
  FakeSeasonsRepository({
    List<LeagueSeason>? seasons,
    List<SeasonParticipant>? participants,
    List<SeasonManagerOption>? managers,
  })  : seasons = List<LeagueSeason>.of(
          seasons ??
              const [
                LeagueSeason(
                  id: 'season-1',
                  leagueId: '42',
                  year: 2024,
                  isComplete: true,
                  regularSeasonGames: 14,
                  numTeams: 2,
                ),
              ],
        ),
        participants = List<SeasonParticipant>.of(
          participants ??
              const [
                SeasonParticipant(
                  id: 'entry-1',
                  seasonId: 'season-1',
                  managerId: 'm1',
                  displayName: 'Alice',
                  wins: 10,
                  losses: 4,
                  pointsFor: 1400,
                  pointsAgainst: 1200,
                  regularSeasonRank: 1,
                ),
                SeasonParticipant(
                  id: 'entry-2',
                  seasonId: 'season-1',
                  managerId: 'm2',
                  displayName: 'Bob',
                  wins: 4,
                  losses: 10,
                  pointsFor: 1100,
                  pointsAgainst: 1400,
                  regularSeasonRank: 2,
                ),
              ],
        ),
        managers = List<SeasonManagerOption>.of(
          managers ??
              const [
                SeasonManagerOption(
                  id: 'm1',
                  displayName: 'Alice',
                  isLeagueMember: true,
                ),
                SeasonManagerOption(
                  id: 'm2',
                  displayName: 'Bob',
                  isLeagueMember: true,
                ),
              ],
        );

  final List<LeagueSeason> seasons;
  final List<SeasonParticipant> participants;
  final List<SeasonManagerOption> managers;
  SeasonFailure? failure;
  var _idCounter = 0;

  void _check() {
    if (failure != null) {
      throw failure!;
    }
  }

  String _nextId(String prefix) => '$prefix-${++_idCounter}';

  @override
  Future<List<LeagueSeason>> fetchSeasons(String leagueId) async {
    _check();
    return [
      for (final season in seasons)
        if (season.leagueId == leagueId) season,
    ];
  }

  @override
  Future<LeagueSeason> fetchSeason(String seasonId) async {
    _check();
    return seasons.firstWhere(
      (season) => season.id == seasonId,
      orElse: () => throw const SeasonNotFoundFailure(),
    );
  }

  SeasonManagerOption? _manager(String id) {
    for (final manager in managers) {
      if (manager.id == id) {
        return manager;
      }
    }
    return null;
  }

  @override
  Future<LeagueSeason> createSeason(CreateSeasonInput input) async {
    _check();
    final season = LeagueSeason(
      id: _nextId('season'),
      leagueId: input.leagueId,
      year: input.year,
      isComplete: input.isComplete,
      regularSeasonGames: input.regularSeasonGames,
      numTeams: input.managerIds.isEmpty ? null : input.managerIds.length,
    );
    seasons.add(season);
    for (final managerId in input.managerIds) {
      participants.add(
        SeasonParticipant(
          id: _nextId('entry'),
          seasonId: season.id,
          managerId: managerId,
          displayName: _manager(managerId)?.displayName ?? managerId,
        ),
      );
    }
    return season;
  }

  @override
  Future<void> updateSeason(UpdateSeasonInput input) async {
    _check();
    final index = seasons.indexWhere((s) => s.id == input.seasonId);
    if (index < 0) {
      throw const SeasonNotFoundFailure();
    }
    final current = seasons[index];
    seasons[index] = LeagueSeason(
      id: current.id,
      leagueId: current.leagueId,
      year: input.year,
      isComplete: input.isComplete,
      regularSeasonGames: input.regularSeasonGames,
      numTeams: current.numTeams,
      championId: input.championId,
      runnerUpId: input.runnerUpId,
      toiletBowlId: input.toiletBowlId,
    );
  }

  @override
  Future<void> deleteSeason(String seasonId) async {
    _check();
    seasons.removeWhere((s) => s.id == seasonId);
    participants.removeWhere((p) => p.seasonId == seasonId);
  }

  @override
  Future<List<SeasonParticipant>> fetchParticipants(String seasonId) async {
    _check();
    return [
      for (final p in participants)
        if (p.seasonId == seasonId) p,
    ];
  }

  @override
  Future<void> addParticipant({
    required String seasonId,
    required String managerId,
  }) async {
    _check();
    final manager = _manager(managerId);
    participants.add(
      SeasonParticipant(
        id: _nextId('entry'),
        seasonId: seasonId,
        managerId: managerId,
        displayName: manager?.displayName ?? managerId,
      ),
    );
  }

  @override
  Future<void> removeParticipant({
    required String seasonId,
    required String managerId,
  }) async {
    _check();
    participants.removeWhere(
      (p) => p.seasonId == seasonId && p.managerId == managerId,
    );
  }

  @override
  Future<void> updateParticipant(UpdateSeasonEntryInput input) async {
    _check();
    final index = participants.indexWhere((p) => p.id == input.entryId);
    if (index < 0) {
      throw const SeasonNotFoundFailure();
    }
    final current = participants[index];
    participants[index] = SeasonParticipant(
      id: current.id,
      seasonId: current.seasonId,
      managerId: current.managerId,
      displayName: current.displayName,
      wins: input.wins,
      losses: input.losses,
      ties: input.ties,
      pointsFor: input.pointsFor,
      pointsAgainst: input.pointsAgainst,
      regularSeasonRank: input.regularSeasonRank,
      finalRank: input.finalRank,
      madePlayoffs: input.madePlayoffs,
    );
  }

  @override
  Future<List<SeasonManagerOption>> fetchEligibleManagers(String leagueId) async {
    _check();
    return managers;
  }

  @override
  Future<SeasonManagerOption> createHistoricalManager(String displayName) async {
    _check();
    final manager = SeasonManagerOption(
      id: _nextId('manager'),
      displayName: displayName.trim(),
    );
    managers.add(manager);
    return manager;
  }

  @override
  Future<void> recomputeStandingsFromMatchups(String seasonId) async {
    _check();
  }
}
