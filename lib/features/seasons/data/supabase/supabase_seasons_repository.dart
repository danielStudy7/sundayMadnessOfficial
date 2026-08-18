import 'package:sunday_madness_official/features/seasons/data/mappers/season_exception_mapper.dart';
import 'package:sunday_madness_official/features/seasons/data/mappers/season_mappers.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/create_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_entry_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/domain/repositories/seasons_repository.dart';
import 'package:sunday_madness_official/features/seasons/domain/season_standings_calculator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Admin-Schreibpfad für `seasons` und `season_entries` (RLS: owner/admin).
class SupabaseSeasonsRepository implements SeasonsRepository {
  SupabaseSeasonsRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const _seasonSelect =
      'id, league_id, year, regular_season_games, num_teams, is_complete, '
      'champion_id, runner_up_id, toilet_bowl_id';

  static const _participantSelect =
      'id, season_id, manager_id, wins, losses, ties, points_for, '
      'points_against, regular_season_rank, final_rank, made_playoffs, '
      'managers(id, display_name)';

  static const _managerColumns = 'id, display_name, is_active';

  @override
  Future<List<LeagueSeason>> fetchSeasons(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('seasons')
          .select(_seasonSelect)
          .eq('league_id', leagueId)
          .order('year', ascending: false);
      return [
        for (final row in _mapRows(rows)) SeasonMappers.season(row),
      ];
    });
  }

  @override
  Future<LeagueSeason> fetchSeason(String seasonId) {
    return _guard(() async {
      final row = await _client
          .from('seasons')
          .select(_seasonSelect)
          .eq('id', seasonId)
          .maybeSingle();
      if (row == null) {
        throw const SeasonNotFoundFailure();
      }
      return SeasonMappers.season(Map<String, dynamic>.from(row));
    });
  }

  @override
  Future<LeagueSeason> createSeason(CreateSeasonInput input) {
    return _guard(() async {
      _validateYear(input.year);
      _validateGames(input.regularSeasonGames);

      final uniqueIds = <String>{};
      for (final id in input.managerIds) {
        if (id.isNotEmpty) {
          uniqueIds.add(id);
        }
      }

      final inserted = await _client
          .from('seasons')
          .insert({
            'league_id': input.leagueId,
            'year': input.year,
            'regular_season_games': input.regularSeasonGames,
            if (uniqueIds.isNotEmpty) 'num_teams': uniqueIds.length,
            'is_complete': input.isComplete,
          })
          .select(_seasonSelect)
          .maybeSingle();

      if (inserted == null) {
        throw const SeasonPermissionFailure();
      }

      final season = SeasonMappers.season(Map<String, dynamic>.from(inserted));

      if (uniqueIds.isNotEmpty) {
        await _client.from('season_entries').insert([
          for (final managerId in uniqueIds)
            {
              'season_id': season.id,
              'manager_id': managerId,
            },
        ]);
      }

      return season;
    });
  }

  @override
  Future<void> updateSeason(UpdateSeasonInput input) {
    return _guard(() async {
      _validateYear(input.year);
      _validateGames(input.regularSeasonGames);

      final updated = await _client
          .from('seasons')
          .update({
            'year': input.year,
            'regular_season_games': input.regularSeasonGames,
            'is_complete': input.isComplete,
            'champion_id': input.championId,
            'runner_up_id': input.runnerUpId,
            'toilet_bowl_id': input.toiletBowlId,
          })
          .eq('id', input.seasonId)
          .select('id');

      if (_mapRows(updated).isEmpty) {
        throw const SeasonPermissionFailure();
      }
    });
  }

  @override
  Future<void> deleteSeason(String seasonId) {
    return _guard(() async {
      final deleted = await _client
          .from('seasons')
          .delete()
          .eq('id', seasonId)
          .select('id');
      if (_mapRows(deleted).isEmpty) {
        throw const SeasonPermissionFailure();
      }
    });
  }

  @override
  Future<List<SeasonParticipant>> fetchParticipants(String seasonId) {
    return _guard(() async {
      final rows = await _client
          .from('season_entries')
          .select(_participantSelect)
          .eq('season_id', seasonId);
      final participants = [
        for (final row in _mapRows(rows)) SeasonMappers.participant(row),
      ];
      participants.sort((a, b) {
        final rankA = a.regularSeasonRank ?? a.finalRank;
        final rankB = b.regularSeasonRank ?? b.finalRank;
        if (rankA != null && rankB != null) {
          return rankA.compareTo(rankB);
        }
        if (rankA != null) {
          return -1;
        }
        if (rankB != null) {
          return 1;
        }
        return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
      });
      return participants;
    });
  }

  @override
  Future<void> addParticipant({
    required String seasonId,
    required String managerId,
  }) {
    return _guard(() async {
      if (managerId.isEmpty) {
        throw const SeasonValidationFailure();
      }
      await _client.from('season_entries').insert({
        'season_id': seasonId,
        'manager_id': managerId,
      });
      await _syncNumTeams(seasonId);
    });
  }

  @override
  Future<void> removeParticipant({
    required String seasonId,
    required String managerId,
  }) {
    return _guard(() async {
      final matchupRows = await _client
          .from('matchups')
          .select('id')
          .eq('season_id', seasonId)
          .or('home_manager_id.eq.$managerId,away_manager_id.eq.$managerId')
          .limit(1);
      if (_mapRows(matchupRows).isNotEmpty) {
        throw const SeasonParticipantInUseFailure();
      }

      final season = await fetchSeason(seasonId);
      final honorPatch = <String, dynamic>{};
      if (season.championId == managerId) {
        honorPatch['champion_id'] = null;
      }
      if (season.runnerUpId == managerId) {
        honorPatch['runner_up_id'] = null;
      }
      if (season.toiletBowlId == managerId) {
        honorPatch['toilet_bowl_id'] = null;
      }
      if (honorPatch.isNotEmpty) {
        await _client.from('seasons').update(honorPatch).eq('id', seasonId);
      }

      final deleted = await _client
          .from('season_entries')
          .delete()
          .eq('season_id', seasonId)
          .eq('manager_id', managerId)
          .select('id');
      if (_mapRows(deleted).isEmpty) {
        throw const SeasonPermissionFailure();
      }
      await _syncNumTeams(seasonId);
    });
  }

  @override
  Future<void> updateParticipant(UpdateSeasonEntryInput input) {
    return _guard(() async {
      if (input.wins < 0 ||
          input.losses < 0 ||
          input.ties < 0 ||
          input.pointsFor < 0 ||
          input.pointsAgainst < 0) {
        throw const SeasonValidationFailure();
      }

      final updated = await _client
          .from('season_entries')
          .update({
            'wins': input.wins,
            'losses': input.losses,
            'ties': input.ties,
            'points_for': input.pointsFor,
            'points_against': input.pointsAgainst,
            'regular_season_rank': input.regularSeasonRank,
            'final_rank': input.finalRank,
            'made_playoffs': input.madePlayoffs,
          })
          .eq('id', input.entryId)
          .select('id');
      if (_mapRows(updated).isEmpty) {
        throw const SeasonPermissionFailure();
      }
    });
  }

  @override
  Future<List<SeasonManagerOption>> fetchEligibleManagers(String leagueId) {
    return _guard(() async {
      final memberRows = await _client
          .from('league_members')
          .select('manager_id, managers!inner($_managerColumns)')
          .eq('league_id', leagueId);

      final historicalRows = await _client
          .from('season_entries')
          .select('manager_id, managers($_managerColumns), seasons!inner(league_id)')
          .eq('seasons.league_id', leagueId);

      final byId = <String, SeasonManagerOption>{};

      void absorb(Map<String, dynamic> row, {required bool isLeagueMember}) {
        final embedded = row['managers'];
        final manager =
            embedded is Map ? Map<String, dynamic>.from(embedded) : null;
        if (manager == null) {
          return;
        }
        final option = SeasonMappers.manager(
          manager,
          isLeagueMember: isLeagueMember,
        );
        final existing = byId[option.id];
        if (existing == null) {
          byId[option.id] = option;
          return;
        }
        if (isLeagueMember && !existing.isLeagueMember) {
          byId[option.id] = SeasonManagerOption(
            id: existing.id,
            displayName: existing.displayName,
            isActive: existing.isActive,
            isLeagueMember: true,
          );
        }
      }

      for (final row in _mapRows(memberRows)) {
        absorb(row, isLeagueMember: true);
      }
      for (final row in _mapRows(historicalRows)) {
        absorb(row, isLeagueMember: false);
      }

      final managers = byId.values.toList()
        ..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
                b.displayName.toLowerCase(),
              ),
        );
      return managers;
    });
  }

  @override
  Future<SeasonManagerOption> createHistoricalManager(String displayName) {
    return _guard(() async {
      final name = displayName.trim();
      if (name.length < 2) {
        throw const SeasonValidationFailure();
      }

      final existing = await _client
          .from('managers')
          .select(_managerColumns)
          .eq('display_name', name)
          .maybeSingle();
      if (existing != null) {
        return SeasonMappers.manager(
          Map<String, dynamic>.from(existing),
          isLeagueMember: false,
        );
      }

      final inserted = await _client
          .from('managers')
          .insert({
            'display_name': name,
            'is_active': false,
          })
          .select(_managerColumns)
          .maybeSingle();
      if (inserted == null) {
        throw const SeasonPermissionFailure();
      }
      return SeasonMappers.manager(
        Map<String, dynamic>.from(inserted),
        isLeagueMember: false,
      );
    });
  }

  @override
  Future<void> recomputeStandingsFromMatchups(String seasonId) {
    return _guard(() async {
      final participants = await fetchParticipants(seasonId);
      final matchupRows = await _client
          .from('matchups')
          .select(
            'home_manager_id, away_manager_id, home_points, away_points, '
            'is_final, is_playoff, is_consolation',
          )
          .eq('season_id', seasonId);

      final totals = SeasonStandingsCalculator.aggregate(
        managerIds: participants.map((p) => p.managerId),
        matchups: [
          for (final row in _mapRows(matchupRows)) SeasonMappers.matchup(row),
        ],
      );
      final ranks = SeasonStandingsCalculator.ranksByWinsThenPf(totals);

      for (final participant in participants) {
        final standing = totals[participant.managerId];
        if (standing == null) {
          continue;
        }
        await _client.from('season_entries').update({
          'wins': standing.wins,
          'losses': standing.losses,
          'ties': standing.ties,
          'points_for': standing.pointsFor,
          'points_against': standing.pointsAgainst,
          'regular_season_rank': ranks[participant.managerId],
        }).eq('id', participant.id);
      }
    });
  }

  Future<void> _syncNumTeams(String seasonId) async {
    final rows = await _client
        .from('season_entries')
        .select('id')
        .eq('season_id', seasonId);
    final count = _mapRows(rows).length;
    await _client.from('seasons').update({
      'num_teams': count == 0 ? null : count,
    }).eq('id', seasonId);
  }

  void _validateYear(int year) {
    if (year < 2000 || year > 2100) {
      throw const SeasonValidationFailure();
    }
  }

  void _validateGames(int games) {
    if (games <= 0) {
      throw const SeasonValidationFailure();
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SeasonFailure {
      rethrow;
    } catch (error) {
      throw SeasonExceptionMapper.map(error);
    }
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) =>
      rows.map((row) => Map<String, dynamic>.from(row as Map)).toList(
            growable: false,
          );
}
