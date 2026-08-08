import 'package:sunday_madness_official/features/leagues/domain/entities/league_manager.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';

/// Eine Zeile aus `league_members` samt zugehörigem Manager.
class LeagueMember {
  const LeagueMember({
    required this.leagueId,
    required this.manager,
    required this.role,
    this.joinedAt,
  });

  final String leagueId;
  final LeagueManager manager;
  final MemberRole role;
  final DateTime? joinedAt;

  String get managerId => manager.id;
}
