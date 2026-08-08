import 'package:sunday_madness_official/features/leagues/domain/entities/invitation_preview.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Alle Methoden werfen bei Fehlern eine [LeagueFailure].
abstract interface class LeaguesRepository {
  /// `managers.id` des eingeloggten Users; null, solange noch kein Manager
  /// angelegt wurde (passiert beim ersten Liga-Beitritt).
  Future<String?> currentManagerId();

  /// Ligen des eingeloggten Users inklusive eigener Rolle.
  Future<List<LeagueMembership>> fetchMyLeagues();

  Future<League> fetchLeague(String leagueId);

  /// Legt Liga, eigenen Manager und die owner-Mitgliedschaft an;
  /// gibt die neue `leagues.id` zurück.
  Future<String> createLeague({
    required String name,
    required LeaguePlatform platform,
    String? externalId,
  });

  Future<List<LeagueMember>> fetchMembers(String leagueId);

  Future<void> updateMemberRole({
    required String leagueId,
    required String managerId,
    required MemberRole role,
  });

  Future<void> removeMember({
    required String leagueId,
    required String managerId,
  });

  /// Nur für owner/admin — für alle anderen ist die Liste leer.
  Future<List<LeagueInvitation>> fetchInvitations(String leagueId);

  Future<LeagueInvitation> createInvitation({
    required String leagueId,
    required MemberRole role,
    String? email,
  });

  Future<void> revokeInvitation(String invitationId);

  /// Status einer Einladung, bevor sie eingelöst wird.
  Future<InvitationPreview> previewInvitation(String token);

  /// Löst die Einladung ein und gibt die `leagues.id` zurück.
  Future<String> redeemInvitation(String token);
}
