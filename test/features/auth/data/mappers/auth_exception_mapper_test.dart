import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/auth_exception_mapper.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';

void main() {
  AuthFailure mapCode(String code) {
    return AuthExceptionMapper.map(
      AuthApiException('error', statusCode: '400', code: code),
    );
  }

  test('maps credential-related codes to AuthInvalidCredentialsFailure', () {
    expect(mapCode('invalid_credentials'), isA<AuthInvalidCredentialsFailure>());
    expect(mapCode('user_banned'), isA<AuthInvalidCredentialsFailure>());
    expect(mapCode('session_expired'), isA<AuthInvalidCredentialsFailure>());
  });

  test('maps duplicate-account codes to AuthEmailAlreadyInUseFailure', () {
    expect(mapCode('email_exists'), isA<AuthEmailAlreadyInUseFailure>());
    expect(mapCode('user_already_exists'), isA<AuthEmailAlreadyInUseFailure>());
  });

  test('maps weak password code and exception type', () {
    expect(mapCode('weak_password'), isA<AuthWeakPasswordFailure>());
    expect(
      AuthExceptionMapper.map(
        AuthWeakPasswordException(
          message: 'weak',
          statusCode: '422',
          reasons: const ['length'],
        ),
      ),
      isA<AuthWeakPasswordFailure>(),
    );
  });

  test('maps user_not_found to AuthUserNotFoundFailure', () {
    expect(mapCode('user_not_found'), isA<AuthUserNotFoundFailure>());
  });

  test('maps email_not_confirmed to AuthEmailNotVerifiedFailure', () {
    expect(mapCode('email_not_confirmed'), isA<AuthEmailNotVerifiedFailure>());
  });

  test('maps identity linking codes', () {
    expect(
      mapCode('identity_already_exists'),
      isA<AuthProviderAlreadyLinkedFailure>(),
    );
    expect(
      mapCode('email_conflict_identity_not_deletable'),
      isA<AuthAccountExistsWithDifferentCredentialFailure>(),
    );
    expect(mapCode('manual_linking_disabled'), isA<AuthConfigurationFailure>());
  });

  test('maps disabled providers to AuthSignUpDisabledFailure', () {
    expect(mapCode('signup_disabled'), isA<AuthSignUpDisabledFailure>());
    expect(mapCode('provider_disabled'), isA<AuthSignUpDisabledFailure>());
    expect(mapCode('email_provider_disabled'), isA<AuthSignUpDisabledFailure>());
  });

  test('maps reauthentication_needed to AuthRequiresRecentLoginFailure', () {
    expect(
      mapCode('reauthentication_needed'),
      isA<AuthRequiresRecentLoginFailure>(),
    );
  });

  test('maps retryable fetch errors to AuthNetworkFailure', () {
    expect(
      AuthExceptionMapper.map(AuthRetryableFetchException()),
      isA<AuthNetworkFailure>(),
    );
  });

  test('maps unknown codes via message fallback', () {
    expect(mapCode('totally_new_code'), isA<AuthUnknownFailure>());
    expect(
      AuthExceptionMapper.map(Exception('The user cancelled the flow')),
      isA<AuthCancelledFailure>(),
    );
    expect(
      AuthExceptionMapper.map(Exception('SocketException: failed host lookup')),
      isA<AuthNetworkFailure>(),
    );
  });
}
