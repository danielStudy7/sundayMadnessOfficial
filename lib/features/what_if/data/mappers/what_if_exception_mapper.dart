import 'package:sunday_madness_official/features/what_if/domain/failures/what_if_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class WhatIfExceptionMapper {
  static WhatIfFailure map(Object error) {
    if (error is PostgrestException) {
      return switch (error.code) {
        '42501' || '403' => const WhatIfPermissionFailure(),
        'PGRST116' => const WhatIfNotFoundFailure(),
        '401' || 'PGRST301' => const WhatIfNotAuthenticatedFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    if (error is AuthException) {
      return const WhatIfNotAuthenticatedFailure();
    }

    return _mapByMessage(error.toString());
  }

  static WhatIfFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();

    if (message.contains('not_authenticated') || message.contains('jwt')) {
      return const WhatIfNotAuthenticatedFailure();
    }
    if (message.contains('permission denied') ||
        message.contains('unauthorized') ||
        message.contains('row-level security') ||
        message.contains('not allowed')) {
      return const WhatIfPermissionFailure();
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timeout')) {
      return const WhatIfNetworkFailure();
    }
    return WhatIfUnknownFailure(rawMessage);
  }
}
