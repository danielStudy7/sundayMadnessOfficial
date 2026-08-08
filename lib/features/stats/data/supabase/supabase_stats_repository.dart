import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_exception_mapper.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_mappers.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/toilet_bowl_row.dart';
import 'package:sunday_madness_official/features/stats/domain/failures/stats_failure.dart';
import 'package:sunday_madness_official/features/stats/domain/repositories/stats_repository.dart';

/// Lädt All-Time-Stats-Views und filtert auf Manager der Liga.
///
/// Views (`v_goat_ranking`, `v_luck_index`, …) sind global — die Liga-
/// Zugehörigkeit wird über Manager-IDs aus `season_entries` gefiltert.
class SupabaseStatsRepository implements StatsRepository {
  SupabaseStatsRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<LeagueStats> fetchLeagueStats(String leagueId) {
    return _guard(() async {
      final managerIds = await _leagueManagerIds(leagueId);
      if (managerIds.isEmpty) {
        return LeagueStats.empty(leagueId);
      }

      final names = await _managerNames(managerIds);

      final views = await (
        _fetchGoat(managerIds),
        _fetchLuck(managerIds),
        _fetchToiletBowl(managerIds),
        _fetchRivalries(managerIds, names),
      ).wait;

      return LeagueStats(
        leagueId: leagueId,
        goatRanking: views.$1,
        luckIndex: views.$2,
        toiletBowl: views.$3,
        rivalries: views.$4,
      );
    });
  }

  Future<Set<String>> _leagueManagerIds(String leagueId) async {
    final rows = await _client
        .from('season_entries')
        .select('manager_id, seasons!inner(league_id)')
        .eq('seasons.league_id', leagueId);
    return {
      for (final row in _mapRows(rows)) row['manager_id'] as String,
    };
  }

  Future<Map<String, String>> _managerNames(Set<String> managerIds) async {
    if (managerIds.isEmpty) {
      return const {};
    }
    final rows = await _client
        .from('managers')
        .select('id, display_name')
        .inFilter('id', managerIds.toList(growable: false));
    return {
      for (final row in _mapRows(rows))
        row['id'] as String:
            (row['display_name'] as String?) ?? 'Unbekannt',
    };
  }

  Future<List<GoatRankingRow>> _fetchGoat(Set<String> managerIds) async {
    final rows = await _client.from('v_goat_ranking').select(
          'manager_id, display_name, championships, win_pct, ppg, '
          'playoff_appearances, goat_score',
        );
    return StatsMappers.goatRanking(_mapRows(rows), managerIds);
  }

  Future<List<LuckIndexRow>> _fetchLuck(Set<String> managerIds) async {
    final rows = await _client.from('v_luck_index').select(
          'manager_id, display_name, actual_win_pct, expected_win_pct, luck',
        );
    return StatsMappers.luckIndex(_mapRows(rows), managerIds);
  }

  Future<List<ToiletBowlRow>> _fetchToiletBowl(Set<String> managerIds) async {
    final rows = await _client.from('v_toilet_bowl').select(
          'manager_id, display_name, last_places, best_finish, avg_finish',
        );
    return StatsMappers.toiletBowl(_mapRows(rows), managerIds);
  }

  Future<List<RivalryPair>> _fetchRivalries(
    Set<String> managerIds,
    Map<String, String> names,
  ) async {
    final rows = await _client
        .from('v_rivalries')
        .select('manager_a, manager_b, total_games, balance');
    return StatsMappers.rivalries(_mapRows(rows), managerIds, names);
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on StatsFailure {
      rethrow;
    } catch (error) {
      throw StatsExceptionMapper.map(error);
    }
  }
}
