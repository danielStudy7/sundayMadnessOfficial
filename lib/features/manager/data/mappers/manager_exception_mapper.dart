import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/manager/domain/failures/manager_failure.dart';

abstract final class ManagerExceptionMapper {
  static ManagerFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const ManagerPermissionFailure(),
        'PGRST116' => const ManagerNotFoundFailure(),
        '401' || 'PGRST301' => const ManagerNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const ManagerNotAuthenticatedFailure();
    }

    if (error is StorageException) {
      return _mapByMessage(error.message);
    }

    return _mapByMessage(error.toString());
  }

  static ManagerFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const ManagerNotAuthenticatedFailure();
    }
    if (message.contains('row-level security') ||
        message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('not allowed')) {
      return const ManagerPermissionFailure();
    }
    if (message.contains('payload too large') ||
        message.contains('mime type') ||
        message.contains('invalid') ||
        message.contains('file size')) {
      return const ManagerInvalidAvatarFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout') ||
        message.contains('bucket not found')) {
      return const ManagerNetworkFailure();
    }
    return const ManagerUnknownFailure();
  }
}
