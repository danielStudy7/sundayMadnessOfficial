sealed class AuthFailure implements Exception {
  const AuthFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class AuthInvalidCredentialsFailure extends AuthFailure {
  const AuthInvalidCredentialsFailure() : super('invalidCredentials');
}

final class AuthEmailAlreadyInUseFailure extends AuthFailure {
  const AuthEmailAlreadyInUseFailure() : super('emailAlreadyInUse');
}

final class AuthWeakPasswordFailure extends AuthFailure {
  const AuthWeakPasswordFailure() : super('weakPassword');
}

final class AuthUserNotFoundFailure extends AuthFailure {
  const AuthUserNotFoundFailure() : super('userNotFound');
}

final class AuthEmailNotVerifiedFailure extends AuthFailure {
  const AuthEmailNotVerifiedFailure() : super('emailNotVerified');
}

final class AuthProviderAlreadyLinkedFailure extends AuthFailure {
  const AuthProviderAlreadyLinkedFailure() : super('providerAlreadyLinked');
}

final class AuthAccountExistsWithDifferentCredentialFailure extends AuthFailure {
  const AuthAccountExistsWithDifferentCredentialFailure()
      : super('accountExistsDifferentCredential');
}

final class AuthCancelledFailure extends AuthFailure {
  const AuthCancelledFailure() : super('cancelled');
}

final class AuthNetworkFailure extends AuthFailure {
  const AuthNetworkFailure() : super('network');
}

final class AuthConfigurationFailure extends AuthFailure {
  const AuthConfigurationFailure() : super('configuration');
}

/// Die Google-Client-ID fehlt im Build — betrifft nur den Google-Login und
/// darf nicht als fehlende Supabase-Konfiguration gemeldet werden.
final class AuthGoogleNotConfiguredFailure extends AuthFailure {
  const AuthGoogleNotConfiguredFailure() : super('googleNotConfigured');
}

/// Der Anbieter ist im Supabase-Dashboard abgeschaltet (nicht in der App).
final class AuthSignUpDisabledFailure extends AuthFailure {
  const AuthSignUpDisabledFailure() : super('signUpDisabled');
}

final class AuthRequiresRecentLoginFailure extends AuthFailure {
  const AuthRequiresRecentLoginFailure() : super('requiresRecentLogin');
}

final class AuthUnknownFailure extends AuthFailure {
  const AuthUnknownFailure() : super('unknown');
}
