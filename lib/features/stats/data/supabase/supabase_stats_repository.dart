import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_exception_mapper.dart';
import 'package:sunday_madness_official/features/stats/data/mappers/stats_mappers.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/domain/failures/stats_failure.dart';
import 'package:sunday_madness_official/features/stats/domain/repositories/stats_repository.dart';

/// Lädt die liga-genauen Stats-Views (`v_league_*` aus 0017–0020).
///
/// Die Views aggregieren pro Liga, deshalb reicht `league_id` als Filter:
/// Saisons anderer Ligen fließen nicht in Bilanz, PPG, Score oder Luck ein.
/// GOAT-Score und All-Time (0018/0020) zählen nur Saisons mit `is_complete`.
/// Die View-Reihenfolge wird explizit mitgeschickt, weil PostgREST das
/// `order by` einer View bei gefilterten Abfragen nicht garantiert.
class SupabaseStatsRepository implements StatsRepository {
  SupabaseStatsRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<LeagueStats> fetchLeagueStats(String leagueId) {
    return _guard(() async {
      final views = await (
        _fetchGoat(leagueId),
        _fetchLuck(leagueId),
        _fetchRivalries(leagueId),
        _fetchAllTime(leagueId),
      ).wait;

      return LeagueStats(
        leagueId: leagueId,
        goatRanking: views.$1,
        luckIndex: views.$2,
        rivalries: views.$3,
        allTime: views.$4,
      );
    });
  }

  Future<List<GoatRankingRow>> _fetchGoat(String leagueId) async {
    final rows = await _client
        .from('v_league_goat_ranking')
        .select(
          'manager_id, display_name, championships, win_pct, ppg, '
          'playoff_appearances, goat_score',
        )
        .eq('league_id', leagueId)
        .order('goat_score', ascending: false);
    return StatsMappers.goatRanking(_mapRows(rows));
  }

  Future<List<LuckIndexRow>> _fetchLuck(String leagueId) async {
    final rows = await _client
        .from('v_league_luck_index')
        .select(
          'manager_id, display_name, actual_win_pct, expected_win_pct, luck',
        )
        .eq('league_id', leagueId)
        .order('luck', ascending: false);
    return StatsMappers.luckIndex(_mapRows(rows));
  }

  Future<List<AllTimeStatsRow>> _fetchAllTime(String leagueId) async {
    final rows = await _client
        .from('v_league_all_time_stats')
        .select(
          'manager_id, display_name, seasons, total_pf, total_pa, '
          'wins, losses, ties, games, ppg, papg, win_pct, '
          'playoff_appearances',
        )
        .eq('league_id', leagueId);
    return StatsMappers.allTime(_mapRows(rows));
  }

  Future<List<RivalryPair>> _fetchRivalries(String leagueId) async {
    final rows = await _client
        .from('v_league_rivalries')
        .select(
          'manager_a, manager_b, manager_a_name, manager_b_name, '
          'total_games, balance',
        )
        .eq('league_id', leagueId)
        .order('total_games', ascending: false)
        .order('balance', ascending: true);
    return StatsMappers.rivalries(_mapRows(rows));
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
