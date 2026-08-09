import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class PickemExceptionMapper {
  static PickemFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => _closedOrPermission(error.message),
        'PGRST116' => const PickemNotFoundFailure(),
        '401' || 'PGRST301' => const PickemNotAuthenticatedFailure(),
        '23514' || '23503' || '23505' => const PickemValidationFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const PickemNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static PickemFailure _closedOrPermission(String rawMessage) {
    final message = rawMessage.toLowerCase();
    if (message.contains('row-level security') ||
        message.contains('matchup_is_open') ||
        message.contains('is_final') ||
        message.contains('policy')) {
      return const PickemClosedFailure();
    }
    return const PickemPermissionFailure();
  }

  static PickemFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const PickemNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('matchup_is_open') ||
        message.contains('is_final')) {
      return const PickemClosedFailure();
    }
    if (message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const PickemPermissionFailure();
    }
    if (message.contains('foreign key') ||
        message.contains('check') ||
        message.contains('violates') ||
        message.contains('duplicate') ||
        message.contains('invalid') ||
        message.contains('required') ||
        message.contains('predicted_winner')) {
      return const PickemValidationFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const PickemNetworkFailure();
    }
    return PickemUnknownFailure(rawMessage);
  }
}
