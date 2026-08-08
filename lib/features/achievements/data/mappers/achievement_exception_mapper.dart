import 'package:sunday_madness_official/features/achievements/domain/failures/achievement_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AchievementExceptionMapper {
  static AchievementFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const AchievementPermissionFailure(),
        'PGRST116' => const AchievementNotFoundFailure(),
        '401' || 'PGRST301' => const AchievementNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const AchievementNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static AchievementFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const AchievementNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const AchievementPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const AchievementNetworkFailure();
    }
    return const AchievementUnknownFailure();
  }
}
