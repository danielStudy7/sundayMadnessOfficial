import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/failures/head_to_head_failure.dart';

abstract final class HeadToHeadExceptionMapper {
  static HeadToHeadFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const HeadToHeadPermissionFailure(),
        'PGRST116' => const HeadToHeadNotFoundFailure(),
        '401' || 'PGRST301' => const HeadToHeadNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const HeadToHeadNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static HeadToHeadFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const HeadToHeadNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return const HeadToHeadPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const HeadToHeadNetworkFailure();
    }
    return const HeadToHeadUnknownFailure();
  }
}
