import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_validators.dart';

void main() {
  group('PasswordValidator', () {
    test('accepts strong password', () {
      expect(PasswordValidator.validate('Secret12'), isNull);
    });

    test('rejects short password', () {
      expect(PasswordValidator.validate('Ab1'), isNotNull);
    });

    test('requires a digit', () {
      expect(PasswordValidator.validate('Secretab'), isNotNull);
    });
  });

  group('EmailValidator', () {
    test('accepts valid email', () {
      expect(EmailValidator.validate('user@example.com'), isNull);
    });

    test('rejects invalid email', () {
      expect(EmailValidator.validate('not-an-email'), isNotNull);
    });
  });
}
