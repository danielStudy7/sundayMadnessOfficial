import 'package:sunday_madness_official/features/leagues/domain/entities/invitation_preview.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_manager.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/manager_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Übersetzt die PostgREST-Rows aus `leagues`, `managers`, `league_members`
/// und `invitations` in Domain-Objekte.
abstract final class LeagueMappers {
  static League league(Map<String, dynamic> row) {
    return League(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? '',
      platform: LeaguePlatform.fromValue(row['platform'] as String?),
      externalId: row['external_id'] as String?,
      createdBy: row['created_by'] as String?,
      createdAt: dateTime(row['created_at']),
    );
  }

  static LeagueManager manager(Map<String, dynamic> row) {
    final status = ManagerStatus.fromValue(row['status'] as String?);
    final isActive = (row['is_active'] as bool?) ?? status.isActive;
    return LeagueManager(
      id: row['id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      userId: row['user_id'] as String?,
      fullName: row['full_name'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      status: row['status'] == null && !isActive
          ? ManagerStatus.ausgetreten
          : status,
    );
  }

  /// Erwartet eine `league_members`-Zeile mit eingebettetem `managers`.
  static LeagueMember member(Map<String, dynamic> row) {
    final embedded = row['managers'];
    final managerRow = embedded is Map
        ? Map<String, dynamic>.from(embedded)
        : <String, dynamic>{};
    return LeagueMember(
      leagueId: row['league_id'] as String,
      manager: manager(managerRow),
      role: MemberRole.fromValue(row['role'] as String?),
      joinedAt: dateTime(row['joined_at']),
    );
  }

  static LeagueInvitation invitation(Map<String, dynamic> row) {
    return LeagueInvitation(
      id: row['id'] as String,
      leagueId: row['league_id'] as String,
      token: (row['token'] as String?) ?? '',
      role: MemberRole.fromValue(row['role'] as String?),
      status: InviteStatus.fromValue(row['status'] as String?),
      expiresAt: dateTime(row['expires_at']) ?? DateTime.now(),
      email: row['email'] as String?,
      invitedBy: row['invited_by'] as String?,
      createdAt: dateTime(row['created_at']),
    );
  }

  /// Ergebnis der RPC `invitation_preview`.
  static InvitationPreview invitationPreview(Map<String, dynamic> row) {
    return InvitationPreview(
      leagueId: row['league_id'] as String,
      leagueName: (row['league_name'] as String?) ?? 'Unbekannte Liga',
      role: MemberRole.fromValue(row['role'] as String?),
      status: InviteStatus.fromValue(row['status'] as String?),
      expiresAt: dateTime(row['expires_at']) ?? DateTime.now(),
      isMember: (row['is_member'] as bool?) ?? false,
    );
  }

  /// Postgres liefert timestamptz als ISO-8601-String.
  static DateTime? dateTime(Object? value) {
    if (value is! String) {
      return null;
    }
    return DateTime.tryParse(value)?.toLocal();
  }

}
