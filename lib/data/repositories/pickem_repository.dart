import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/open_matchup.dart';
import 'package:sunday_madness_official/data/models/pickem_pick.dart';
import 'package:sunday_madness_official/data/models/pickem_result.dart';
import 'package:sunday_madness_official/data/models/pickem_standing.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table and view access for weekly pick'em.
class PickemRepository with SupabaseRepositoryBase {
  PickemRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<PickemPick>> fetchPicks({
    String? matchupId,
    String? managerId,
  }) async {
    var query = client.from('pickem_picks').select();
    if (matchupId != null) {
      query = query.eq('matchup_id', matchupId);
    }
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    final rows = await query;
    return mapRows(rows).map(PickemPick.fromJson).toList(growable: false);
  }

  Future<PickemPick?> fetchPick({
    required String matchupId,
    required String managerId,
  }) async {
    final row = await client
        .from('pickem_picks')
        .select()
        .eq('matchup_id', matchupId)
        .eq('manager_id', managerId)
        .maybeSingle();
    if (row == null) return null;
    return PickemPick.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<PickemResult>> fetchResults({
    String? seasonId,
    String? managerId,
  }) async {
    var query = client.from('v_pickem_results').select();
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    final rows = await query;
    return mapRows(rows).map(PickemResult.fromJson).toList(growable: false);
  }

  Future<List<PickemStanding>> fetchStandings(String seasonId) async {
    final rows = await client
        .from('v_pickem_standings')
        .select()
        .eq('season_id', seasonId)
        .order('correct', ascending: false);
    return mapRows(rows).map(PickemStanding.fromJson).toList(growable: false);
  }

  Future<List<OpenMatchup>> fetchOpenMatchups({
    String? leagueId,
    String? seasonId,
    int? week,
  }) async {
    var query = client.from('v_open_matchups').select();
    if (leagueId != null) {
      query = query.eq('league_id', leagueId);
    }
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (week != null) {
      query = query.eq('week', week);
    }
    final rows = await query.order('week').order('home_manager_id');
    return mapRows(rows).map(OpenMatchup.fromJson).toList(growable: false);
  }
}
