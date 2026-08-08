import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class TradeExceptionMapper {
  static TradeFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const TradePermissionFailure(),
        'PGRST116' => const TradeNotFoundFailure(),
        '401' || 'PGRST301' => const TradeNotAuthenticatedFailure(),
        '23514' || '23503' => const TradeValidationFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const TradeNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static TradeFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const TradeNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const TradePermissionFailure();
    }
    if (message.contains('foreign key') ||
        message.contains('check') ||
        message.contains('violates') ||
        message.contains('invalid') ||
        message.contains('required')) {
      return const TradeValidationFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const TradeNetworkFailure();
    }
    return TradeUnknownFailure(rawMessage);
  }
}
