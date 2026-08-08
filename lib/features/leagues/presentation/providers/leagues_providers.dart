import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/leagues/data/supabase/supabase_leagues_repository.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/domain/repositories/leagues_repository.dart';

final leaguesRepositoryProvider = Provider<LeaguesRepository>((ref) {
  return SupabaseLeaguesRepository();
});

/// `managers.id` des eingeloggten Users — null, solange er weder eine Liga
/// erstellt noch eine Einladung eingelöst hat.
final currentManagerIdProvider = FutureProvider<String?>((ref) {
  ref.watch(currentUserProvider);
  return ref.watch(leaguesRepositoryProvider).currentManagerId();
});

final myLeaguesProvider = FutureProvider<List<LeagueMembership>>((ref) {
  ref.watch(currentUserProvider);
  return ref.watch(leaguesRepositoryProvider).fetchMyLeagues();
});

final leagueProvider = FutureProvider.family<League, String>((ref, leagueId) {
  return ref.watch(leaguesRepositoryProvider).fetchLeague(leagueId);
});

final leagueMembersProvider =
    FutureProvider.family<List<LeagueMember>, String>((ref, leagueId) {
  return ref.watch(leaguesRepositoryProvider).fetchMembers(leagueId);
});

/// Eigene Rolle in der Liga; null, wenn der User dort kein Mitglied ist.
final myLeagueRoleProvider =
    FutureProvider.family<MemberRole?, String>((ref, leagueId) async {
  // Schneller Pfad: Rolle steckt schon in der Ligen-Übersicht.
  final memberships = await ref.watch(myLeaguesProvider.future);
  for (final membership in memberships) {
    if (membership.league.id == leagueId) {
      return membership.role;
    }
  }

  final managerId = await ref.watch(currentManagerIdProvider.future);
  if (managerId == null) {
    return null;
  }

  final members = await ref.watch(leagueMembersProvider(leagueId).future);
  for (final member in members) {
    if (member.managerId == managerId) {
      return member.role;
    }
  }
  return null;
});

/// Nur owner/admin sehen Einladungen (Policy `invitations_admin`).
final leagueInvitationsProvider =
    FutureProvider.family<List<LeagueInvitation>, String>((ref, leagueId) async {
  final role = await ref.watch(myLeagueRoleProvider(leagueId).future);
  if (role == null || !role.canManageLeague) {
    return const <LeagueInvitation>[];
  }
  return ref.watch(leaguesRepositoryProvider).fetchInvitations(leagueId);
});
