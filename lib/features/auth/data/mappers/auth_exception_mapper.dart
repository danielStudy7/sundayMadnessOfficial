import 'package:firebase_auth/firebase_auth.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';

abstract final class AuthExceptionMapper {
  static AuthFailure map(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' ||
        'wrong-password' ||
        'invalid-credential' ||
        'user-disabled' =>
          const AuthInvalidCredentialsFailure(),
        'email-already-in-use' => const AuthEmailAlreadyInUseFailure(),
        'weak-password' => const AuthWeakPasswordFailure(),
        'user-not-found' => const AuthUserNotFoundFailure(),
        'provider-already-linked' => const AuthProviderAlreadyLinkedFailure(),
        'account-exists-with-different-credential' =>
          const AuthAccountExistsWithDifferentCredentialFailure(),
        'network-request-failed' => const AuthNetworkFailure(),
        'operation-not-allowed' => const AuthConfigurationFailure(),
        'requires-recent-login' => const AuthRequiresRecentLoginFailure(),
        _ => const AuthUnknownFailure(),
      };
    }

    final message = error.toString().toLowerCase();
    if (message.contains('cancel') || message.contains('aborted')) {
      return const AuthCancelledFailure();
    }
    if (message.contains('network')) {
      return const AuthNetworkFailure();
    }

    return const AuthUnknownFailure();
  }
}
