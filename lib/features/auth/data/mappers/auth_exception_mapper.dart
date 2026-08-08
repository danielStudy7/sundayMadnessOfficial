import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';

abstract final class AuthExceptionMapper {
  static AuthFailure map(Object error) {
    if (error is AuthWeakPasswordException) {
      return const AuthWeakPasswordFailure();
    }

    if (error is AuthRetryableFetchException) {
      return const AuthNetworkFailure();
    }

    if (error is AuthException) {
      return switch (error.code) {
        'invalid_credentials' ||
        'user_banned' ||
        'session_expired' ||
        'refresh_token_not_found' ||
        'bad_jwt' =>
          const AuthInvalidCredentialsFailure(),
        'email_exists' ||
        'user_already_exists' =>
          const AuthEmailAlreadyInUseFailure(),
        'weak_password' => const AuthWeakPasswordFailure(),
        'user_not_found' => const AuthUserNotFoundFailure(),
        'email_not_confirmed' => const AuthEmailNotVerifiedFailure(),
        'identity_already_exists' ||
        'single_identity_not_deletable' =>
          const AuthProviderAlreadyLinkedFailure(),
        'email_conflict_identity_not_deletable' =>
          const AuthAccountExistsWithDifferentCredentialFailure(),
        'signup_disabled' ||
        'provider_disabled' ||
        'email_provider_disabled' =>
          const AuthSignUpDisabledFailure(),
        'manual_linking_disabled' => const AuthConfigurationFailure(),
        'reauthentication_needed' ||
        'insufficient_aal' =>
          const AuthRequiresRecentLoginFailure(),
        _ => _mapByMessage(error.message),
      };
    }

    return _mapByMessage(error.toString());
  }

  static AuthFailure _mapByMessage(String rawMessage) {
    final message = rawMessage.toLowerCase();
    if (message.contains('cancel') || message.contains('aborted')) {
      return const AuthCancelledFailure();
    }
    if (message.contains('network') || message.contains('socket')) {
      return const AuthNetworkFailure();
    }
    return const AuthUnknownFailure();
  }
}
