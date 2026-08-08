import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/features/leagues/data/mappers/league_exception_mapper.dart';
import 'package:sunday_madness_official/features/leagues/data/mappers/league_mappers.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invitation_preview.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';
import 'package:sunday_madness_official/features/leagues/domain/repositories/leagues_repository.dart';

/// Alle Queries sind auf die Policies aus 0002_rls.sql zugeschnitten:
///
/// * Lesen läuft direkt über die Tabellen — `leagues_read`, `members_read` und
///   `managers_read` liefern genau die erlaubten Zeilen, ohne dass wir zusätzlich
///   filtern müssten.
/// * Schreibende Admin-Aktionen (Rollen, Einladungen) laufen ebenfalls direkt;
///   fehlt die Rolle, filtert RLS die Zeilen weg — deshalb hängt an jedem
///   Update/Delete ein `.select()`, dessen leeres Ergebnis wir als fehlende
///   Berechtigung melden statt es stillschweigend zu schlucken.
/// * Liga anlegen und Einladung einlösen sind über RLS allein nicht möglich und
///   laufen über die SECURITY-DEFINER-Funktionen aus 0006_league_membership.sql.
class SupabaseLeaguesRepository implements LeaguesRepository {
  SupabaseLeaguesRepository({SupabaseClient? client, Env? config})
      : _clientOverride = client,
        _config = config ?? Env.instance;

  final SupabaseClient? _clientOverride;
  final Env _config;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const _leagueColumns =
      'id, name, platform, external_id, created_by, created_at';
  // `status` (0007) bewusst weglassen — ohne Migration liefert PostgREST 42703
  // und die Mitglieder-Seite bricht. Mapper leitet Status aus `is_active` ab.
  static const _managerColumns =
      'id, user_id, display_name, full_name, avatar_url, is_active';

  @override
  Future<String?> currentManagerId() {
    return _guard(() async {
      final userId = _requireUserId();
      final row = await _client
          .from('managers')
          .select('id')
          .eq('user_id', userId)
          .limit(1)
          .maybeSingle();

      return row?['id'] as String?;
    });
  }

  @override
  Future<List<LeagueMembership>> fetchMyLeagues() {
    return _guard(() async {
      final managerId = await currentManagerId();
      if (managerId == null) {
        return const <LeagueMembership>[];
      }

      // `members_read` liefert alle Mitglieder der eigenen Ligen. Das reicht in
      // einem Rutsch für die eigene Rolle und die Mitgliederzahl je Liga.
      final rows = await _client
          .from('league_members')
          .select('league_id, manager_id, role, joined_at, '
              'leagues!inner($_leagueColumns)');

      final memberCounts = <String, int>{};
      for (final row in rows) {
        final leagueId = row['league_id'] as String;
        memberCounts[leagueId] = (memberCounts[leagueId] ?? 0) + 1;
      }

      final memberships = <LeagueMembership>[];
      for (final row in rows) {
        if (row['manager_id'] != managerId) {
          continue;
        }
        final league =
            LeagueMappers.league(row['leagues'] as Map<String, dynamic>);
        memberships.add(
          LeagueMembership(
            league: league,
            role: MemberRole.fromValue(row['role'] as String?),
            memberCount: memberCounts[league.id] ?? 1,
            joinedAt: LeagueMappers.dateTime(row['joined_at']),
          ),
        );
      }

      memberships.sort(
        (a, b) => a.league.name.toLowerCase().compareTo(
              b.league.name.toLowerCase(),
            ),
      );
      return memberships;
    });
  }

  @override
  Future<League> fetchLeague(String leagueId) {
    return _guard(() async {
      final row = await _client
          .from('leagues')
          .select(_leagueColumns)
          .eq('id', leagueId)
          .maybeSingle();

      if (row == null) {
        throw const LeagueNotFoundFailure();
      }
      return LeagueMappers.league(row);
    });
  }

  @override
  Future<String> createLeague({
    required String name,
    required LeaguePlatform platform,
    String? externalId,
  }) {
    return _guard(() async {
      _requireUserId();

      final leagueId = await _client.rpc<dynamic>(
        'create_league',
        params: {
          'p_name': name.trim(),
          'p_platform': platform.value,
          'p_external_id': externalId?.trim(),
        },
      );

      return leagueId as String;
    });
  }

  @override
  Future<List<LeagueMember>> fetchMembers(String leagueId) {
    return _guard(() async {
      final rows = await _client
          .from('league_members')
          .select('league_id, manager_id, role, joined_at, '
              'managers!inner($_managerColumns)')
          .eq('league_id', leagueId);

      final members = rows.map(LeagueMappers.member).toList();
      members.sort((a, b) {
        final byRole = a.role.index.compareTo(b.role.index);
        if (byRole != 0) {
          return byRole;
        }
        return a.manager.displayName.toLowerCase().compareTo(
              b.manager.displayName.toLowerCase(),
            );
      });
      return members;
    });
  }

  @override
  Future<void> updateMemberRole({
    required String leagueId,
    required String managerId,
    required MemberRole role,
  }) {
    return _guard(() async {
      final updated = await _client
          .from('league_members')
          .update({'role': role.value})
          .eq('league_id', leagueId)
          .eq('manager_id', managerId)
          .select('manager_id');

      if (updated.isEmpty) {
        throw const LeaguePermissionFailure();
      }
    });
  }

  @override
  Future<void> removeMember({
    required String leagueId,
    required String managerId,
  }) {
    return _guard(() async {
      final deleted = await _client
          .from('league_members')
          .delete()
          .eq('league_id', leagueId)
          .eq('manager_id', managerId)
          .select('manager_id');

      if (deleted.isEmpty) {
        throw const LeaguePermissionFailure();
      }
    });
  }

  @override
  Future<List<LeagueInvitation>> fetchInvitations(String leagueId) {
    return _guard(() async {
      // `invitations_admin` ist die einzige Policy: Nicht-Admins bekommen
      // hier eine leere Liste statt eines Fehlers.
      final rows = await _client
          .from('invitations')
          .select()
          .eq('league_id', leagueId)
          .order('created_at', ascending: false);

      return rows.map(LeagueMappers.invitation).toList();
    });
  }

  @override
  Future<LeagueInvitation> createInvitation({
    required String leagueId,
    required MemberRole role,
    String? email,
  }) {
    return _guard(() async {
      final userId = _requireUserId();
      final trimmedEmail = email?.trim();

      final row = await _client
          .from('invitations')
          .insert({
            'league_id': leagueId,
            'role': role.value,
            'invited_by': userId,
            if (trimmedEmail != null && trimmedEmail.isNotEmpty)
              'email': trimmedEmail,
          })
          .select()
          .single();

      return LeagueMappers.invitation(row);
    });
  }

  @override
  Future<void> revokeInvitation(String invitationId) {
    return _guard(() async {
      final deleted = await _client
          .from('invitations')
          .delete()
          .eq('id', invitationId)
          .select('id');

      if (deleted.isEmpty) {
        throw const LeaguePermissionFailure();
      }
    });
  }

  @override
  Future<InvitationPreview> previewInvitation(String token) {
    return _guard(() async {
      _requireUserId();

      final result = await _client.rpc<dynamic>(
        'invitation_preview',
        params: {'p_token': token.trim()},
      );

      if (result is! Map<String, dynamic>) {
        throw const InvitationNotFoundFailure();
      }
      return LeagueMappers.invitationPreview(result);
    });
  }

  @override
  Future<String> redeemInvitation(String token) {
    return _guard(() async {
      _requireUserId();

      final leagueId = await _client.rpc<dynamic>(
        'redeem_invitation',
        params: {'p_token': token.trim()},
      );

      return leagueId as String;
    });
  }

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const LeagueNotAuthenticatedFailure();
    }
    return userId;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    if (!_config.isSupabaseConfigured) {
      throw const LeagueConfigurationFailure();
    }
    try {
      return await action();
    } on LeagueFailure {
      rethrow;
    } catch (error) {
      throw LeagueExceptionMapper.map(error);
    }
  }
}
