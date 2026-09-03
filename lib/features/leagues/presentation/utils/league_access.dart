import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';

/// Ob der eingeloggte User die Liga verwalten darf (owner/admin).
///
/// Schneller Pfad ist die Ligen-Übersicht, die die Rolle schon mitbringt;
/// erst wenn die Liga dort nicht auftaucht, wird die Einzelabfrage gelesen.
///
/// Der Rückfall ist bewusst `false`: solange die Rolle lädt oder nicht
/// geladen werden konnte, bleiben Admin-Aktionen ausgeblendet. Sie wären
/// sonst für jeden sichtbar, dessen Rollenabfrage fehlschlägt.
bool watchCanManageLeague(WidgetRef ref, String leagueId) {
  final memberships = ref.watch(myLeaguesProvider).asData?.value;
  if (memberships != null) {
    for (final membership in memberships) {
      if (membership.league.id == leagueId) {
        return membership.role.canManageLeague;
      }
    }
  }

  final role = ref.watch(myLeagueRoleProvider(leagueId)).asData?.value;
  return role?.canManageLeague ?? false;
}
