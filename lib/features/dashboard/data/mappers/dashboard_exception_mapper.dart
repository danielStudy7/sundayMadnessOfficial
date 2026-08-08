import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/dashboard/domain/failures/dashboard_failure.dart';

abstract final class DashboardExceptionMapper {
  static DashboardFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const DashboardPermissionFailure(),
        'PGRST116' => const DashboardNotFoundFailure(),
        '401' || 'PGRST301' => const DashboardNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const DashboardNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static DashboardFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const DashboardNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return const DashboardPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const DashboardNetworkFailure();
    }
    return const DashboardUnknownFailure();
  }
}
