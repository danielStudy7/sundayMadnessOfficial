import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/manager/data/mappers/manager_exception_mapper.dart';
import 'package:sunday_madness_official/features/manager/data/mappers/manager_mappers.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_profile.dart';
import 'package:sunday_madness_official/features/manager/domain/failures/manager_failure.dart';
import 'package:sunday_madness_official/features/manager/domain/repositories/manager_repository.dart';

/// Lädt Profil, Trophy Room, All-Time-Stats und Rangverlauf.
///
/// Avatar-Upload schreibt in den Storage-Bucket `avatars` (Migration 0008)
/// und aktualisiert `managers.avatar_url` (Policy `managers_self_update`).
class SupabaseManagerRepository implements ManagerRepository {
  SupabaseManagerRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const _avatarBucket = 'avatars';
  static const _maxAvatarBytes = 2 * 1024 * 1024;

  @override
  Future<ManagerProfile> fetchProfile(String managerId) {
    return _guard(() async {
      final managerRow = await _client
          .from('managers')
          // `status` (0007) weglassen — ohne Migration sonst 42703.
          // Mapper leitet den Status aus `is_active` ab.
          .select('id, display_name, full_name, avatar_url, is_active')
          .eq('id', managerId)
          .maybeSingle();

      if (managerRow == null) {
        throw const ManagerNotFoundFailure();
      }

      final results = await (
        _client
            .from('v_trophy_room')
            .select(
              'manager_id, display_name, championships, runner_ups, '
              'toilet_bowls, regular_season_titles',
            )
            .eq('manager_id', managerId)
            .maybeSingle(),
        _client
            .from('v_all_time_stats')
            .select(
              'manager_id, display_name, seasons, total_pf, total_pa, '
              'wins, losses, ties, games, ppg, papg, win_pct, '
              'playoff_appearances',
            )
            .eq('manager_id', managerId)
            .maybeSingle(),
        _client
            .from('season_entries')
            .select('final_rank, seasons!inner(year)')
            .eq('manager_id', managerId),
      ).wait;

      return ManagerProfile(
        info: ManagerMappers.info(Map<String, dynamic>.from(managerRow)),
        trophyRoom: ManagerMappers.trophyRoom(
          results.$1 == null
              ? null
              : Map<String, dynamic>.from(results.$1!),
        ),
        allTimeStats: ManagerMappers.allTimeStats(
          results.$2 == null
              ? null
              : Map<String, dynamic>.from(results.$2!),
        ),
        careerRanks: ManagerMappers.careerRanks(_mapRows(results.$3)),
      );
    });
  }

  @override
  Future<String> uploadAvatar({
    required List<int> bytes,
    required String contentType,
  }) {
    return _guard(() async {
      final userId = _requireUserId();
      final extension = _extensionForContentType(contentType);
      if (extension == null || bytes.isEmpty || bytes.length > _maxAvatarBytes) {
        throw const ManagerInvalidAvatarFailure();
      }

      final path = '$userId/avatar.$extension';
      final data = Uint8List.fromList(bytes);

      await _client.storage.from(_avatarBucket).uploadBinary(
            path,
            data,
            fileOptions: FileOptions(
              upsert: true,
              contentType: contentType,
            ),
          );

      final publicUrl =
          _client.storage.from(_avatarBucket).getPublicUrl(path);
      final avatarUrl =
          '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      final updated = await _client
          .from('managers')
          .update({'avatar_url': avatarUrl})
          .eq('user_id', userId)
          .select('id');

      if (updated.isEmpty) {
        throw const ManagerPermissionFailure();
      }

      return avatarUrl;
    });
  }

  @override
  Future<void> clearAvatar() {
    return _guard(() async {
      final userId = _requireUserId();

      final updated = await _client
          .from('managers')
          .update({'avatar_url': null})
          .eq('user_id', userId)
          .select('id');

      if (updated.isEmpty) {
        throw const ManagerPermissionFailure();
      }

      // Best effort: alle bekannten Avatar-Endungen im eigenen Ordner löschen.
      try {
        await _client.storage.from(_avatarBucket).remove([
          '$userId/avatar.jpg',
          '$userId/avatar.jpeg',
          '$userId/avatar.png',
          '$userId/avatar.webp',
        ]);
      } on Object {
        // URL ist bereits geleert — Storage-Cleanup ist optional.
      }
    });
  }

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const ManagerNotAuthenticatedFailure();
    }
    return userId;
  }

  static String? _extensionForContentType(String contentType) {
    final normalized = contentType.toLowerCase().split(';').first.trim();
    return switch (normalized) {
      'image/jpeg' || 'image/jpg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => null,
    };
  }

  List<Map<String, dynamic>> _mapRows(List<dynamic> rows) {
    return rows
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ManagerFailure {
      rethrow;
    } catch (error) {
      throw ManagerExceptionMapper.map(error);
    }
  }
}
