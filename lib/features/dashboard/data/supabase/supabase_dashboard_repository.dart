import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/dashboard/data/mappers/dashboard_exception_mapper.dart';
import 'package:sunday_madness_official/features/dashboard/data/mappers/dashboard_mappers.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_season.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';
import 'package:sunday_madness_official/features/dashboard/domain/failures/dashboard_failure.dart';
import 'package:sunday_madness_official/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Lädt Saison-Tabelle und Highlights für eine Liga.
///
/// Die Highlights kommen aus den liga-genauen Views (`v_league_all_time_stats`,
/// `v_league_goat_ranking`), damit PPG und GOAT-Score nur Saisons dieser Liga
/// enthalten. GOAT-Score und All-Time-PPG zählen erst Saisons mit
/// `is_complete`.
class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const _managerEmbed = 'managers(id, display_name)';

  @override
  Future<LeagueDashboard> fetchDashboard(
    String leagueId, {
    String? seasonId,
  }) {
    return _guard(() async {
      final seasonRows = await _fetchSeasons(leagueId);
      if (seasonRows.isEmpty) {
        return LeagueDashboard.empty(leagueId);
      }

      final seasons = [
        for (final row in seasonRows)
          DashboardSeason(
            id: row['id'] as String,
            year: DashboardMappers.asInt(row['year']),
            isComplete: (row['is_complete'] as bool?) ?? false,
          ),
      ];

      final selectedRow = _pickSeason(seasonRows, seasonId);
      final selectedId = selectedRow['id'] as String;
      final seasonYear = DashboardMappers.asInt(selectedRow['year']);
      final seasonComplete = (selectedRow['is_complete'] as bool?) ?? false;

      final standings = await _fetchStandings(selectedId);

      // Highlights sind nice-to-have — View-Fehler dürfen die Tabelle
      // nicht komplett ausblenden.
      final allTimeTopScorer = await _tryFetch(
        () => _fetchTopScorer(leagueId),
      );
      final goat = await _tryFetch(
        () => _fetchGoat(leagueId),
      );
      final seasonChampion = await _tryFetch(
        () => _resolveSeasonChampion(selectedRow),
      );

      return LeagueDashboard(
        leagueId: leagueId,
        seasons: seasons,
        selectedSeasonId: selectedId,
        seasonYear: seasonYear,
        seasonComplete: seasonComplete,
        standings: standings,
        allTimeTopScorer: allTimeTopScorer,
        goat: goat,
        seasonChampion: seasonChampion,
        seasonTopScorer:
            DashboardMappers.seasonTopScorerFromStandings(standings),
      );
    });
  }

  Future<T?> _tryFetch<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on Object {
      return null;
    }
  }

  Map<String, dynamic> _pickSeason(
    List<Map<String, dynamic>> seasons,
    String? seasonId,
  ) {
    if (seasonId != null) {
      for (final season in seasons) {
        if (season['id'] == seasonId) {
          return season;
        }
      }
    }
    return seasons.first;
  }

  Future<List<Map<String, dynamic>>> _fetchSeasons(String leagueId) async {
    final rows = await _client
        .from('seasons')
        .select('id, year, is_complete, champion_id')
        .eq('league_id', leagueId)
        .order('year', ascending: false);
    return _mapRows(rows);
  }

  Future<List<StandingRow>> _fetchStandings(String seasonId) async {
    final rows = await _client
        .from('season_entries')
        .select(
          'manager_id, wins, losses, ties, points_for, points_against, '
          'regular_season_rank, final_rank, made_playoffs, $_managerEmbed',
        )
        .eq('season_id', seasonId);
    final mapped =
        _mapRows(rows).map(DashboardMappers.standingRow).toList(growable: false);
    return DashboardMappers.sortStandings(mapped);
  }

  Future<DashboardHighlight?> _resolveSeasonChampion(
    Map<String, dynamic> season,
  ) async {
    final championId = season['champion_id'] as String?;
    if (championId == null) {
      return null;
    }

    final row = await _client
        .from('managers')
        .select('id, display_name')
        .eq('id', championId)
        .maybeSingle();
    if (row == null) {
      return null;
    }
    return DashboardMappers.championHighlight(
      managerId: championId,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
    );
  }

  Future<DashboardHighlight?> _fetchTopScorer(String leagueId) async {
    final rows = await _client
        .from('v_league_all_time_stats')
        .select('manager_id, display_name, ppg')
        .eq('league_id', leagueId);
    return DashboardMappers.topScorerFromStats(_mapRows(rows));
  }

  Future<DashboardHighlight?> _fetchGoat(String leagueId) async {
    final rows = await _client
        .from('v_league_goat_ranking')
        .select('manager_id, display_name, goat_score')
        .eq('league_id', leagueId)
        .order('goat_score', ascending: false)
        .limit(1);
    return DashboardMappers.goatFromRanking(_mapRows(rows));
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DashboardFailure {
      rethrow;
    } catch (error) {
      throw DashboardExceptionMapper.map(error);
    }
  }
}
