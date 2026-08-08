import 'package:sunday_madness_official/features/achievements/data/mappers/achievement_exception_mapper.dart';
import 'package:sunday_madness_official/features/achievements/data/mappers/achievement_mappers.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/award_season_option.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';
import 'package:sunday_madness_official/features/achievements/domain/failures/achievement_failure.dart';
import 'package:sunday_madness_official/features/achievements/domain/repositories/achievements_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Liest Achievement-Katalog / Manager-Badges und vergibt Badges manuell.
class SupabaseAchievementsRepository implements AchievementsRepository {
  SupabaseAchievementsRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<List<AchievementDef>> fetchCatalog() {
    return _guard(() async {
      final rows = await _client
          .from('achievements')
          .select('id, code, name, description, icon, category, is_auto')
          .order('category')
          .order('name');
      return [
        for (final row in _mapRows(rows)) AchievementMappers.def(row),
      ];
    });
  }

  @override
  Future<List<ManagerBadge>> fetchManagerBadges(String managerId) {
    return _guard(() async {
      final rows = await _client
          .from('manager_achievements')
          .select(
            'id, manager_id, achievement_id, season_id, earned_at, '
            'achievements(id, code, name, description, icon, category, is_auto), '
            'seasons(year)',
          )
          .eq('manager_id', managerId)
          .order('earned_at', ascending: false);

      return [
        for (final row in _mapRows(rows)) AchievementMappers.badge(row),
      ];
    });
  }

  @override
  Future<List<AwardSeasonOption>> fetchAwardableSeasons() {
    return _guard(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AchievementNotAuthenticatedFailure();
      }

      final managerRow = await _client
          .from('managers')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();
      if (managerRow == null) {
        return const [];
      }
      final managerId = managerRow['id'] as String;

      final membershipRows = await _client
          .from('league_members')
          .select('league_id, role')
          .eq('manager_id', managerId)
          .inFilter('role', ['owner', 'admin']);

      final leagueIds = [
        for (final row in _mapRows(membershipRows)) row['league_id'] as String,
      ];
      if (leagueIds.isEmpty) {
        return const [];
      }

      final seasonRows = await _client
          .from('seasons')
          .select('id, year, leagues(name)')
          .inFilter('league_id', leagueIds)
          .order('year', ascending: false);

      return [
        for (final row in _mapRows(seasonRows))
          AchievementMappers.awardSeason(row),
      ];
    });
  }

  @override
  Future<void> awardBadge({
    required String managerId,
    required String achievementId,
    String? seasonId,
  }) {
    return _guard(() async {
      if (managerId.isEmpty || achievementId.isEmpty) {
        throw const AchievementValidationFailure();
      }

      await _client.from('manager_achievements').insert({
        'manager_id': managerId,
        'achievement_id': achievementId,
        'season_id': ?seasonId,
      });
    });
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AchievementFailure {
      rethrow;
    } catch (error) {
      throw AchievementExceptionMapper.map(error);
    }
  }
}
