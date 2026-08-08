import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/invitation.dart';
import 'package:sunday_madness_official/data/models/league.dart';
import 'package:sunday_madness_official/data/models/league_member.dart';
import 'package:sunday_madness_official/data/models/manager.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table access for leagues, managers, members, and invitations.
class LeagueRepository with SupabaseRepositoryBase {
  LeagueRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<League>> fetchLeagues() async {
    final rows = await client.from('leagues').select().order('name');
    return mapRows(rows).map(League.fromJson).toList(growable: false);
  }

  Future<League?> fetchLeague(String id) async {
    final row =
        await client.from('leagues').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return League.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<Manager>> fetchManagers({bool activeOnly = false}) async {
    var query = client.from('managers').select();
    if (activeOnly) {
      query = query.eq('is_active', true);
    }
    final rows = await query.order('display_name');
    return mapRows(rows).map(Manager.fromJson).toList(growable: false);
  }

  Future<Manager?> fetchManager(String id) async {
    final row =
        await client.from('managers').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return Manager.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<LeagueMember>> fetchLeagueMembers(String leagueId) async {
    final rows = await client
        .from('league_members')
        .select()
        .eq('league_id', leagueId)
        .order('joined_at');
    return mapRows(rows).map(LeagueMember.fromJson).toList(growable: false);
  }

  Future<List<Invitation>> fetchInvitations(String leagueId) async {
    final rows = await client
        .from('invitations')
        .select()
        .eq('league_id', leagueId)
        .order('created_at', ascending: false);
    return mapRows(rows).map(Invitation.fromJson).toList(growable: false);
  }
}
