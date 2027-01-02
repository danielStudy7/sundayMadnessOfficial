import 'dart:math';

import 'package:sunday_madness_official/features/interactions/data/mappers/interactions_exception_mapper.dart';
import 'package:sunday_madness_official/features/interactions/data/mappers/interactions_mappers.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/league_fact_snapshot.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';
import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';
import 'package:sunday_madness_official/features/interactions/domain/league_fact_builder.dart';
import 'package:sunday_madness_official/features/interactions/domain/repositories/interactions_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Rivalen-Banner (`v_rivalry_banner` / `v_league_rivalries`) und Liga-Fakten.
class SupabaseInteractionsRepository implements InteractionsRepository {
  SupabaseInteractionsRepository({SupabaseClient? client})
    : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  final _random = Random();

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<RivalryBannerInfo?> fetchRivalryBanner({
    required String leagueId,
    required String managerId,
  }) {
    return _guard(() async {
      final upcoming = await _fetchUpcomingDuel(
        leagueId: leagueId,
        managerId: managerId,
      );
      if (upcoming != null) {
        return upcoming;
      }
      return _fetchWorstRival(leagueId: leagueId, managerId: managerId);
    });
  }

  @override
  Future<DailyLeagueFact?> fetchRandomLeagueFact(String leagueId) {
    return _guard(() async {
      final snapshot = await _fetchFactSnapshot(leagueId);
      final facts = LeagueFactBuilder.build(snapshot);
      return LeagueFactBuilder.pick(facts, seed: _random.nextInt(1 << 30));
    });
  }

  Future<LeagueFactSnapshot> _fetchFactSnapshot(String leagueId) async {
    final seasonRows = _mapRows(
      await _client
          .from('seasons')
          .select('id, year, is_complete, champion_id')
          .eq('league_id', leagueId),
    );
    final seasons = [
      for (final row in seasonRows)
        LeagueFactSeason(
          seasonId: row['id'] as String,
          year: InteractionsMappers.asInt(row['year']),
          isComplete: (row['is_complete'] as bool?) ?? false,
          championId: row['champion_id'] as String?,
        ),
    ];
    final seasonIds = [for (final season in seasons) season.seasonId];
    if (seasonIds.isEmpty) {
      return LeagueFactSnapshot(
        leagueId: leagueId,
        managerNames: const {},
        seasons: const [],
        weeklyScores: const [],
        matchups: const [],
        seasonPoints: const [],
      );
    }

    final entryRows = _mapRows(
      await _client
          .from('season_entries')
          .select('season_id, manager_id, points_for, managers(display_name)')
          .inFilter('season_id', seasonIds),
    );
    final matchupRows = _mapRows(
      await _client
          .from('matchups')
          .select(
            'season_id, week, home_manager_id, away_manager_id, '
            'home_points, away_points, is_final',
          )
          .inFilter('season_id', seasonIds)
          .eq('is_final', true),
    );

    final yearBySeason = {
      for (final season in seasons) season.seasonId: season.year,
    };
    final names = <String, String>{};
    final seasonPoints = <LeagueFactSeasonPoints>[];
    for (final row in entryRows) {
      final managerId = row['manager_id'] as String?;
      if (managerId == null) {
        continue;
      }
      final manager = row['managers'];
      if (manager is Map && manager['display_name'] is String) {
        names[managerId] = manager['display_name'] as String;
      }
      final seasonId = row['season_id'] as String?;
      if (seasonId == null || !yearBySeason.containsKey(seasonId)) {
        continue;
      }
      seasonPoints.add(
        LeagueFactSeasonPoints(
          seasonId: seasonId,
          year: yearBySeason[seasonId]!,
          managerId: managerId,
          pointsFor: InteractionsMappers.asDoubleOrNull(row['points_for']) ?? 0,
        ),
      );
    }

    final weeklyScores = <LeagueFactWeeklyScore>[];
    final matchups = <LeagueFactMatchup>[];
    for (final row in matchupRows) {
      final seasonId = row['season_id'] as String?;
      if (seasonId == null || !yearBySeason.containsKey(seasonId)) {
        continue;
      }
      final year = yearBySeason[seasonId]!;
      final week = InteractionsMappers.asInt(row['week']);
      final homeId = row['home_manager_id'] as String?;
      final awayId = row['away_manager_id'] as String?;
      final homePts =
          InteractionsMappers.asDoubleOrNull(row['home_points']) ?? 0;
      final awayPts =
          InteractionsMappers.asDoubleOrNull(row['away_points']) ?? 0;
      if (homeId == null || awayId == null) {
        continue;
      }
      matchups.add(
        LeagueFactMatchup(
          seasonId: seasonId,
          year: year,
          week: week,
          homeManagerId: homeId,
          awayManagerId: awayId,
          homePoints: homePts,
          awayPoints: awayPts,
        ),
      );
      weeklyScores.add(
        LeagueFactWeeklyScore(
          seasonId: seasonId,
          year: year,
          week: week,
          managerId: homeId,
          score: homePts,
        ),
      );
      weeklyScores.add(
        LeagueFactWeeklyScore(
          seasonId: seasonId,
          year: year,
          week: week,
          managerId: awayId,
          score: awayPts,
        ),
      );
    }

    return LeagueFactSnapshot(
      leagueId: leagueId,
      managerNames: names,
      seasons: seasons,
      weeklyScores: weeklyScores,
      matchups: matchups,
      seasonPoints: seasonPoints,
    );
  }

  Future<RivalryBannerInfo?> _fetchUpcomingDuel({
    required String leagueId,
    required String managerId,
  }) async {
    final rows = await _client
        .from('v_rivalry_banner')
        .select()
        .eq('league_id', leagueId)
        .eq('manager_id', managerId)
        .order('week')
        .limit(1);
    final mapped = _mapRows(rows);
    if (mapped.isEmpty) {
      return null;
    }
    final row = mapped.first;
    final opponentId = row['opponent_id'] as String;
    final avatarUrl = await _fetchAvatarUrl(opponentId);
    return InteractionsMappers.fromBannerRow(row, opponentAvatarUrl: avatarUrl);
  }

  Future<RivalryBannerInfo?> _fetchWorstRival({
    required String leagueId,
    required String managerId,
  }) async {
    final rivalryRows = await _client
        .from('v_league_rivalries')
        .select('manager_a, manager_b, total_games, balance')
        .eq('league_id', leagueId);
    final candidates = <({String opponentId, num totalGames, num balance})>[];

    for (final row in _mapRows(rivalryRows)) {
      final a = row['manager_a'] as String?;
      final b = row['manager_b'] as String?;
      if (a == null || b == null) {
        continue;
      }
      final involvesMe = a == managerId || b == managerId;
      if (!involvesMe) {
        continue;
      }
      candidates.add((
        opponentId: a == managerId ? b : a,
        totalGames: row['total_games'] as num? ?? 0,
        balance: row['balance'] as num? ?? 0,
      ));
    }

    if (candidates.isEmpty) {
      return null;
    }

    candidates.sort((left, right) {
      final byGames = right.totalGames.compareTo(left.totalGames);
      if (byGames != 0) {
        return byGames;
      }
      return left.balance.compareTo(right.balance);
    });

    final opponentId = candidates.first.opponentId;
    final results = await (
      _client
          .from('v_league_head_to_head')
          .select('games, wins, losses, ties, avg_pf, avg_pa')
          .eq('league_id', leagueId)
          .eq('manager_id', managerId)
          .eq('opponent_id', opponentId)
          .maybeSingle(),
      _fetchManagerProfile(opponentId),
      _fetchLastMeeting(
        leagueId: leagueId,
        managerId: managerId,
        opponentId: opponentId,
      ),
    ).wait;

    final h2h = results.$1;
    final profile = results.$2;
    final last = results.$3;

    return InteractionsMappers.fromRivalFallback(
      managerId: managerId,
      opponentId: opponentId,
      opponentName: profile.name,
      opponentAvatarUrl: profile.avatarUrl,
      h2hRow: h2h == null ? null : Map<String, dynamic>.from(h2h),
      lastMeetingWeek: last?.week,
      lastMeetingYear: last?.year,
      lastPf: last?.pf,
      lastPa: last?.pa,
    );
  }

  Future<_LastMeeting?> _fetchLastMeeting({
    required String leagueId,
    required String managerId,
    required String opponentId,
  }) async {
    final sideRows = await _client
        .from('v_matchup_sides')
        .select('season_id, week, pf, pa')
        .eq('manager_id', managerId)
        .eq('opponent_id', opponentId)
        .eq('is_final', true);
    final sides = _mapRows(sideRows);
    if (sides.isEmpty) {
      return null;
    }

    final seasonIds = <String>{
      for (final row in sides)
        if (row['season_id'] is String) row['season_id'] as String,
    };
    if (seasonIds.isEmpty) {
      return null;
    }

    final seasonRows = await _client
        .from('seasons')
        .select('id, year')
        .eq('league_id', leagueId)
        .inFilter('id', seasonIds.toList(growable: false));
    final yearBySeason = <String, int>{
      for (final row in _mapRows(seasonRows))
        row['id'] as String: InteractionsMappers.asInt(row['year']),
    };

    _LastMeeting? best;
    for (final row in sides) {
      final seasonId = row['season_id'] as String?;
      if (seasonId == null || !yearBySeason.containsKey(seasonId)) {
        continue;
      }
      final year = yearBySeason[seasonId]!;
      final week = InteractionsMappers.asInt(row['week']);
      final pf = InteractionsMappers.asDoubleOrNull(row['pf']);
      final pa = InteractionsMappers.asDoubleOrNull(row['pa']);
      if (pf == null || pa == null) {
        continue;
      }
      final candidate = _LastMeeting(week: week, year: year, pf: pf, pa: pa);
      if (best == null ||
          candidate.year > best.year ||
          (candidate.year == best.year && candidate.week > best.week)) {
        best = candidate;
      }
    }
    return best;
  }

  Future<String?> _fetchAvatarUrl(String managerId) async {
    final row = await _client
        .from('managers')
        .select('avatar_url')
        .eq('id', managerId)
        .maybeSingle();
    if (row == null) {
      return null;
    }
    return row['avatar_url'] as String?;
  }

  Future<({String name, String? avatarUrl})> _fetchManagerProfile(
    String managerId,
  ) async {
    final row = await _client
        .from('managers')
        .select('display_name, avatar_url')
        .eq('id', managerId)
        .maybeSingle();
    if (row == null) {
      return (name: 'Unbekannt', avatarUrl: null);
    }
    return (
      name: (row['display_name'] as String?) ?? 'Unbekannt',
      avatarUrl: row['avatar_url'] as String?,
    );
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on InteractionsFailure {
      rethrow;
    } catch (error) {
      throw InteractionsExceptionMapper.map(error);
    }
  }
}

class _LastMeeting {
  const _LastMeeting({
    required this.week,
    required this.year,
    required this.pf,
    required this.pa,
  });

  final int week;
  final int year;
  final double pf;
  final double pa;
}
