import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/achievement.dart';
import 'package:sunday_madness_official/data/models/manager_achievement.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table access for achievements and manager awards.
class AchievementRepository with SupabaseRepositoryBase {
  AchievementRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<Achievement>> fetchAchievements() async {
    final rows = await client.from('achievements').select().order('name');
    return mapRows(rows).map(Achievement.fromJson).toList(growable: false);
  }

  Future<Achievement?> fetchAchievement(String id) async {
    final row =
        await client.from('achievements').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return Achievement.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<ManagerAchievement>> fetchManagerAchievements(
    String managerId,
  ) async {
    final rows = await client
        .from('manager_achievements')
        .select()
        .eq('manager_id', managerId)
        .order('earned_at', ascending: false);
    return mapRows(rows)
        .map(ManagerAchievement.fromJson)
        .toList(growable: false);
  }

  Future<List<ManagerAchievement>> fetchSeasonAchievements(
    String seasonId,
  ) async {
    final rows = await client
        .from('manager_achievements')
        .select()
        .eq('season_id', seasonId)
        .order('earned_at', ascending: false);
    return mapRows(rows)
        .map(ManagerAchievement.fromJson)
        .toList(growable: false);
  }
}
