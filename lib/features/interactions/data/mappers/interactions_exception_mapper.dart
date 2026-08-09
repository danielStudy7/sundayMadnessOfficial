import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class InteractionsExceptionMapper {
  static InteractionsFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const InteractionsPermissionFailure(),
        'PGRST116' => const InteractionsNotFoundFailure(),
        '401' || 'PGRST301' => const InteractionsNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const InteractionsNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static InteractionsFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const InteractionsNotAuthenticatedFailure();
    }
    if (message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('row-level security') ||
        message.contains('not allowed')) {
      return const InteractionsPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const InteractionsNetworkFailure();
    }
    return InteractionsUnknownFailure(rawMessage);
  }
}
