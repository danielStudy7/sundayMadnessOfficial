import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/league_fact.dart';
import 'package:sunday_madness_official/data/models/rivalry_banner.dart';
import 'package:sunday_madness_official/data/models/what_if_schedule.dart';
import 'package:sunday_madness_official/data/models/what_if_summary.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Read-only access to what-if, rivalry, and league-fact views.
class InsightsRepository with SupabaseRepositoryBase {
  InsightsRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<WhatIfSchedule>> fetchWhatIfSchedule({
    required String seasonId,
    String? managerId,
    String? scheduleOf,
  }) async {
    var query =
        client.from('v_what_if_schedule').select().eq('season_id', seasonId);
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    if (scheduleOf != null) {
      query = query.eq('schedule_of', scheduleOf);
    }
    final rows = await query;
    return mapRows(rows).map(WhatIfSchedule.fromJson).toList(growable: false);
  }

  Future<List<WhatIfSummary>> fetchWhatIfSummary({
    required String seasonId,
    String? managerId,
  }) async {
    var query =
        client.from('v_what_if_summary').select().eq('season_id', seasonId);
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    final rows = await query;
    return mapRows(rows).map(WhatIfSummary.fromJson).toList(growable: false);
  }

  Future<List<RivalryBanner>> fetchRivalryBanner({
    String? leagueId,
    String? seasonId,
    String? managerId,
  }) async {
    var query = client.from('v_rivalry_banner').select();
    if (leagueId != null) {
      query = query.eq('league_id', leagueId);
    }
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    final rows = await query;
    return mapRows(rows).map(RivalryBanner.fromJson).toList(growable: false);
  }

  Future<List<LeagueFact>> fetchLeagueFacts(String leagueId) async {
    final rows = await client
        .from('v_league_facts')
        .select()
        .eq('league_id', leagueId);
    return mapRows(rows).map(LeagueFact.fromJson).toList(growable: false);
  }

  Future<LeagueFact?> fetchRandomLeagueFact(String leagueId) async {
    final rows = await client.rpc(
      'random_league_fact',
      params: {'lid': leagueId},
    );
    final mapped = mapRows(rows as List);
    if (mapped.isEmpty) return null;
    return LeagueFact.fromJson({
      ...mapped.first,
      'league_id': leagueId,
    });
  }
}
