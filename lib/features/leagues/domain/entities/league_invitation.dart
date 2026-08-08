import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Eine Zeile aus `invitations` — nur für owner/admin sichtbar
/// (Policy `invitations_admin` in 0002_rls.sql).
class LeagueInvitation {
  const LeagueInvitation({
    required this.id,
    required this.leagueId,
    required this.token,
    required this.role,
    required this.status,
    required this.expiresAt,
    this.email,
    this.invitedBy,
    this.createdAt,
  });

  final String id;
  final String leagueId;
  final String token;
  final MemberRole role;
  final InviteStatus status;
  final DateTime expiresAt;
  final String? email;
  final String? invitedBy;
  final DateTime? createdAt;

  bool get isExpired =>
      status == InviteStatus.expired || !expiresAt.isAfter(DateTime.now());

  /// Nur offene, noch gültige Einladungen lassen sich einlösen.
  bool get isRedeemable => status == InviteStatus.pending && !isExpired;

  /// Der Status inklusive abgelaufener Frist — `expires_at` wird in der DB
  /// erst beim Einlösen ausgewertet, die Zeile bleibt bis dahin 'pending'.
  InviteStatus get effectiveStatus =>
      status == InviteStatus.pending && isExpired ? InviteStatus.expired : status;
}
