import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Vorschau auf eine Einladung, bevor sie eingelöst wird. Kommt aus der
/// SECURITY-DEFINER-Funktion `invitation_preview` — Eingeladene dürfen
/// `invitations` selbst nicht lesen.
class InvitationPreview {
  const InvitationPreview({
    required this.leagueId,
    required this.leagueName,
    required this.role,
    required this.status,
    required this.expiresAt,
    required this.isMember,
  });

  final String leagueId;
  final String leagueName;
  final MemberRole role;
  final InviteStatus status;
  final DateTime expiresAt;

  /// True, wenn der eingeloggte User bereits in dieser Liga ist.
  final bool isMember;

  bool get isRedeemable => status == InviteStatus.pending;
}
