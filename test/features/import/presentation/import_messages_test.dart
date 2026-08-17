import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/presentation/utils/import_messages.dart';

void main() {
  group('ImportMessages', () {
    test('maps missing external_id failure', () {
      final message = ImportMessages.forFailure(
        const ImportMissingExternalIdFailure(),
      );
      expect(message, contains('external_id'));
    });

    test('formats sleeper success', () {
      final message = ImportMessages.sleeperSuccess(
        seasonCount: 2,
        matchupCount: 40,
        managerCount: 12,
      );
      expect(message, contains('2 Saisons'));
      expect(message, contains('40 Matchups'));
      expect(message, contains('12 Manager'));
      expect(message, isNot(contains('Trades')));
    });

    test('formats sleeper success with trades', () {
      final message = ImportMessages.sleeperSuccess(
        seasonCount: 1,
        matchupCount: 12,
        managerCount: 10,
        tradeCount: 4,
      );
      expect(message, contains('4 Trades'));
    });
  });
}
