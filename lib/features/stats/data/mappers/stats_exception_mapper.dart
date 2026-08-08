import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/stats/domain/failures/stats_failure.dart';

abstract final class StatsExceptionMapper {
  static StatsFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const StatsPermissionFailure(),
        'PGRST116' => const StatsNotFoundFailure(),
        '401' || 'PGRST301' => const StatsNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const StatsNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static StatsFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const StatsNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return const StatsPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const StatsNetworkFailure();
    }
    return const StatsUnknownFailure();
  }
}
