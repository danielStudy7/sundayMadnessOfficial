import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SeasonExceptionMapper {
  static SeasonFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const SeasonPermissionFailure(),
        'PGRST116' => const SeasonNotFoundFailure(),
        '401' || 'PGRST301' => const SeasonNotAuthenticatedFailure(),
        '23505' => _mapUniqueViolation(error.message),
        '23514' || '23503' => const SeasonValidationFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const SeasonNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static SeasonFailure _mapUniqueViolation(String rawMessage) {
    final message = rawMessage.toLowerCase();
    if (message.contains('seasons_league_id_year') ||
        message.contains('(league_id, year)')) {
      return const SeasonDuplicateYearFailure();
    }
    if (message.contains('managers_display_name') ||
        message.contains('display_name')) {
      return const SeasonDuplicateManagerFailure();
    }
    return const SeasonDuplicateYearFailure();
  }

  static SeasonFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const SeasonNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const SeasonPermissionFailure();
    }
    if (message.contains('duplicate key') && message.contains('year')) {
      return const SeasonDuplicateYearFailure();
    }
    if (message.contains('duplicate') && message.contains('display_name')) {
      return const SeasonDuplicateManagerFailure();
    }
    if (message.contains('foreign key') ||
        message.contains('check') ||
        message.contains('violates') ||
        message.contains('duplicate') ||
        message.contains('invalid') ||
        message.contains('required')) {
      return const SeasonValidationFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const SeasonNetworkFailure();
    }
    return SeasonUnknownFailure(rawMessage);
  }
}
