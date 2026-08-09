import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class MatchupExceptionMapper {
  static MatchupFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const MatchupPermissionFailure(),
        'PGRST116' => const MatchupNotFoundFailure(),
        '401' || 'PGRST301' => const MatchupNotAuthenticatedFailure(),
        '23514' || '23503' || '23505' => const MatchupValidationFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const MatchupNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static MatchupFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const MatchupNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const MatchupPermissionFailure();
    }
    if (message.contains('foreign key') ||
        message.contains('check') ||
        message.contains('violates') ||
        message.contains('duplicate') ||
        message.contains('invalid') ||
        message.contains('required') ||
        message.contains('predicted_winner')) {
      return const MatchupValidationFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const MatchupNetworkFailure();
    }
    return MatchupUnknownFailure(rawMessage);
  }
}
