import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/matchup.dart';
import 'package:sunday_madness_official/data/models/season.dart';
import 'package:sunday_madness_official/data/models/season_entry.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table access for seasons, season entries, and matchups.
class SeasonRepository with SupabaseRepositoryBase {
  SeasonRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<Season>> fetchSeasons(String leagueId) async {
    final rows = await client
        .from('seasons')
        .select()
        .eq('league_id', leagueId)
        .order('year', ascending: false);
    return mapRows(rows).map(Season.fromJson).toList(growable: false);
  }

  Future<Season?> fetchSeason(String id) async {
    final row =
        await client.from('seasons').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return Season.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<SeasonEntry>> fetchSeasonEntries(String seasonId) async {
    final rows = await client
        .from('season_entries')
        .select()
        .eq('season_id', seasonId)
        .order('final_rank');
    return mapRows(rows).map(SeasonEntry.fromJson).toList(growable: false);
  }

  Future<List<Matchup>> fetchMatchups(String seasonId, {int? week}) async {
    var query = client.from('matchups').select().eq('season_id', seasonId);
    if (week != null) {
      query = query.eq('week', week);
    }
    final rows = await query.order('week').order('home_manager_id');
    return mapRows(rows).map(Matchup.fromJson).toList(growable: false);
  }
}
