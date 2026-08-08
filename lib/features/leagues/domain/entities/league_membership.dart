import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Eine Liga aus Sicht des eingeloggten Users: die Liga plus die eigene Rolle.
class LeagueMembership {
  const LeagueMembership({
    required this.league,
    required this.role,
    required this.memberCount,
    this.joinedAt,
  });

  final League league;
  final MemberRole role;
  final int memberCount;
  final DateTime? joinedAt;

  bool get canManage => role.canManageLeague;
}
