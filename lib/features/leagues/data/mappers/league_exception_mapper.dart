import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';

abstract final class LeagueExceptionMapper {
  static LeagueFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        // Postgres wirft für Policy-Verstöße 42501, PostgREST spiegelt 403.
        '42501' || '403' => const LeaguePermissionFailure(),
        // `.single()` ohne Treffer — meist RLS, die die Zeile wegfiltert.
        'PGRST116' => const LeagueNotFoundFailure(),
        '23505' => const LeagueUnknownFailure(),
        '401' || 'PGRST301' => const LeagueNotAuthenticatedFailure(),
        // P0001 = `raise exception` aus 0006_league_membership.sql.
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const LeagueNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  /// Die Meldungen stammen aus den `raise exception`-Aufrufen in
  /// 0006_league_membership.sql bzw. aus Transportfehlern.
  static LeagueFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const LeagueNotAuthenticatedFailure();
    }
    if (message.contains('league_name_required')) {
      return const LeagueNameRequiredFailure();
    }
    if (message.contains('invitation_not_found')) {
      return const InvitationNotFoundFailure();
    }
    if (message.contains('invitation_expired')) {
      return const InvitationExpiredFailure();
    }
    if (message.contains('invitation_already_used')) {
      return const InvitationAlreadyUsedFailure();
    }
    if (message.contains('invitation_declined')) {
      return const InvitationDeclinedFailure();
    }
    if (message.contains('last_owner')) {
      return const LeagueLastOwnerFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return const LeaguePermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const LeagueNetworkFailure();
    }
    return const LeagueUnknownFailure();
  }
}
