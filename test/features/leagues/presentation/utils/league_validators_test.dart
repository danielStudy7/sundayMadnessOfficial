import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_validators.dart';

void main() {
  group('LeagueNameValidator', () {
    test('akzeptiert einen normalen Namen', () {
      expect(LeagueNameValidator.validate('Sunday Madness'), isNull);
    });

    test('lehnt leere und zu kurze Namen ab', () {
      expect(LeagueNameValidator.validate('   '), isNotNull);
      expect(LeagueNameValidator.validate('AB'), isNotNull);
    });

    test('lehnt zu lange Namen ab', () {
      expect(LeagueNameValidator.validate('x' * 61), isNotNull);
    });
  });

  group('InvitationTokenValidator', () {
    test('akzeptiert 32 Hex-Zeichen inklusive Leerraum drumherum', () {
      expect(
        InvitationTokenValidator.validate(' a1b2c3d4e5f60718293a4b5c6d7e8f90 '),
        isNull,
      );
    });

    test('lehnt leere und falsch lange Codes ab', () {
      expect(InvitationTokenValidator.validate(''), isNotNull);
      expect(InvitationTokenValidator.validate('abc123'), isNotNull);
    });

    test('lehnt Zeichen außerhalb des Hex-Alphabets ab', () {
      expect(
        InvitationTokenValidator.validate('z1b2c3d4e5f60718293a4b5c6d7e8f90'),
        isNotNull,
      );
    });
  });
}
