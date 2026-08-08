import 'package:sunday_madness_official/features/leagues/domain/entities/invitation_preview.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_manager.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';
import 'package:sunday_madness_official/features/leagues/domain/repositories/leagues_repository.dart';

/// In-Memory-Stand-in für [LeaguesRepository]. Bildet die Regeln nach, die in
/// echt aus RLS und den Funktionen in 0006_league_membership.sql kommen:
/// Liga erstellen macht zum Owner, Einladungen sehen nur owner/admin, und der
/// letzte Owner lässt sich nicht entfernen.
class FakeLeaguesRepository implements LeaguesRepository {
  FakeLeaguesRepository({this.managerId = 'manager-1'});

  /// null simuliert einen User, der noch keinen `managers`-Eintrag hat.
  String? managerId;

  final List<League> leagues = [];
  final List<LeagueMember> members = [];
  final List<LeagueInvitation> invitations = [];

  /// Wird bei jeder Methode geworfen, wenn gesetzt — für Fehlerpfade im Test.
  LeagueFailure? failure;

  var _idCounter = 0;

  String _nextId(String prefix) => '$prefix-${++_idCounter}';

  /// Legt eine Liga mit dem übergebenen Mitglied an, ohne den Create-Flow.
  League seedLeague({
    required String name,
    MemberRole role = MemberRole.owner,
    String? ownerManagerId,
    String? ownerDisplayName,
  }) {
    final league = League(
      id: _nextId('league'),
      name: name,
      platform: LeaguePlatform.nflFantasy,
    );
    leagues.add(league);
    members.add(
      LeagueMember(
        leagueId: league.id,
        manager: LeagueManager(
          id: ownerManagerId ?? managerId ?? 'manager-1',
          displayName: ownerDisplayName ?? 'Testuser',
          userId: 'user-1',
        ),
        role: role,
        joinedAt: DateTime(2026, 8, 1),
      ),
    );
    return league;
  }

  void _check() {
    if (failure != null) {
      throw failure!;
    }
  }

  MemberRole? _roleIn(String leagueId) {
    for (final member in members) {
      if (member.leagueId == leagueId && member.managerId == managerId) {
        return member.role;
      }
    }
    return null;
  }

  @override
  Future<String?> currentManagerId() async {
    _check();
    return managerId;
  }

  @override
  Future<List<LeagueMembership>> fetchMyLeagues() async {
    _check();
    final memberships = <LeagueMembership>[];
    for (final league in leagues) {
      final role = _roleIn(league.id);
      if (role == null) {
        continue;
      }
      memberships.add(
        LeagueMembership(
          league: league,
          role: role,
          memberCount:
              members.where((member) => member.leagueId == league.id).length,
        ),
      );
    }
    return memberships;
  }

  @override
  Future<League> fetchLeague(String leagueId) async {
    _check();
    for (final league in leagues) {
      if (league.id == leagueId) {
        return league;
      }
    }
    throw const LeagueNotFoundFailure();
  }

  @override
  Future<String> createLeague({
    required String name,
    required LeaguePlatform platform,
    String? externalId,
  }) async {
    _check();
    managerId ??= 'manager-1';

    final league = League(
      id: _nextId('league'),
      name: name.trim(),
      platform: platform,
      externalId: externalId,
    );
    leagues.add(league);
    members.add(
      LeagueMember(
        leagueId: league.id,
        manager: LeagueManager(
          id: managerId!,
          displayName: 'Testuser',
          userId: 'user-1',
        ),
        role: MemberRole.owner,
        joinedAt: DateTime(2026, 8, 1),
      ),
    );
    return league.id;
  }

  @override
  Future<List<LeagueMember>> fetchMembers(String leagueId) async {
    _check();
    return members.where((member) => member.leagueId == leagueId).toList();
  }

  @override
  Future<void> updateMemberRole({
    required String leagueId,
    required String managerId,
    required MemberRole role,
  }) async {
    _check();
    _requireAdmin(leagueId);

    final index = members.indexWhere(
      (member) => member.leagueId == leagueId && member.managerId == managerId,
    );
    if (index < 0) {
      throw const LeagueNotFoundFailure();
    }

    final existing = members[index];
    if (existing.role == MemberRole.owner && role != MemberRole.owner) {
      _requireAnotherOwner(leagueId, managerId);
    }

    members[index] = LeagueMember(
      leagueId: existing.leagueId,
      manager: existing.manager,
      role: role,
      joinedAt: existing.joinedAt,
    );
  }

  @override
  Future<void> removeMember({
    required String leagueId,
    required String managerId,
  }) async {
    _check();
    _requireAdmin(leagueId);

    final index = members.indexWhere(
      (member) => member.leagueId == leagueId && member.managerId == managerId,
    );
    if (index < 0) {
      throw const LeagueNotFoundFailure();
    }
    if (members[index].role == MemberRole.owner) {
      _requireAnotherOwner(leagueId, managerId);
    }
    members.removeAt(index);
  }

  @override
  Future<List<LeagueInvitation>> fetchInvitations(String leagueId) async {
    _check();
    if (!(_roleIn(leagueId)?.canManageLeague ?? false)) {
      return const [];
    }
    return invitations
        .where((invitation) => invitation.leagueId == leagueId)
        .toList();
  }

  @override
  Future<LeagueInvitation> createInvitation({
    required String leagueId,
    required MemberRole role,
    String? email,
  }) async {
    _check();
    _requireAdmin(leagueId);

    final invitation = LeagueInvitation(
      id: _nextId('invitation'),
      leagueId: leagueId,
      token: 'a1b2c3d4e5f60718293a4b5c6d7e8f90',
      role: role,
      status: InviteStatus.pending,
      expiresAt: DateTime.now().add(const Duration(days: 14)),
      email: email,
    );
    invitations.add(invitation);
    return invitation;
  }

  @override
  Future<void> revokeInvitation(String invitationId) async {
    _check();
    invitations.removeWhere((invitation) => invitation.id == invitationId);
  }

  @override
  Future<InvitationPreview> previewInvitation(String token) async {
    _check();
    final invitation = _findByToken(token);
    return InvitationPreview(
      leagueId: invitation.leagueId,
      leagueName: (await fetchLeague(invitation.leagueId)).name,
      role: invitation.role,
      status: invitation.effectiveStatus,
      expiresAt: invitation.expiresAt,
      isMember: _roleIn(invitation.leagueId) != null,
    );
  }

  @override
  Future<String> redeemInvitation(String token) async {
    _check();
    final invitation = _findByToken(token);
    if (!invitation.isRedeemable) {
      throw invitation.isExpired
          ? const InvitationExpiredFailure()
          : const InvitationAlreadyUsedFailure();
    }

    managerId ??= 'manager-1';
    if (_roleIn(invitation.leagueId) == null) {
      members.add(
        LeagueMember(
          leagueId: invitation.leagueId,
          manager: LeagueManager(
            id: managerId!,
            displayName: 'Testuser',
            userId: 'user-1',
          ),
          role: invitation.role,
          joinedAt: DateTime(2026, 8, 2),
        ),
      );
    }

    final index = invitations.indexWhere((entry) => entry.id == invitation.id);
    invitations[index] = LeagueInvitation(
      id: invitation.id,
      leagueId: invitation.leagueId,
      token: invitation.token,
      role: invitation.role,
      status: InviteStatus.accepted,
      expiresAt: invitation.expiresAt,
      email: invitation.email,
    );

    return invitation.leagueId;
  }

  LeagueInvitation _findByToken(String token) {
    for (final invitation in invitations) {
      if (invitation.token == token.trim()) {
        return invitation;
      }
    }
    throw const InvitationNotFoundFailure();
  }

  void _requireAdmin(String leagueId) {
    if (!(_roleIn(leagueId)?.canManageLeague ?? false)) {
      throw const LeaguePermissionFailure();
    }
  }

  void _requireAnotherOwner(String leagueId, String managerId) {
    final owners = members.where(
      (member) =>
          member.leagueId == leagueId && member.role == MemberRole.owner,
    );
    if (owners.length <= 1) {
      throw const LeagueLastOwnerFailure();
    }
  }
}
