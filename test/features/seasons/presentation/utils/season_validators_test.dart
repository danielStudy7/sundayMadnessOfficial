import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_validators.dart';

void main() {
  group('SeasonYearValidator', () {
    test('akzeptiert Jahre im Bereich 2000–2100', () {
      expect(SeasonYearValidator.validate('2019'), isNull);
      expect(SeasonYearValidator.validate('2000'), isNull);
      expect(SeasonYearValidator.validate('2100'), isNull);
    });

    test('lehnt Vergangenheit vor 2000 und Zukunft nach 2100 ab', () {
      expect(SeasonYearValidator.validate('1999'), isNotNull);
      expect(SeasonYearValidator.validate('2101'), isNotNull);
      expect(SeasonYearValidator.validate('abc'), isNotNull);
      expect(SeasonYearValidator.validate(''), isNotNull);
    });

    test('markiert vergangene Jahre als abgeschlossen', () {
      expect(
        SeasonYearValidator.isCompleteByDefault(
          2020,
          now: DateTime(2026, 8, 18),
        ),
        isTrue,
      );
      expect(
        SeasonYearValidator.isCompleteByDefault(
          2026,
          now: DateTime(2026, 8, 18),
        ),
        isFalse,
      );
    });
  });

  group('SeasonGamesValidator', () {
    test('fordert positive Spielanzahl', () {
      expect(SeasonGamesValidator.validate('14'), isNull);
      expect(SeasonGamesValidator.validate('0'), isNotNull);
      expect(SeasonGamesValidator.validate('31'), isNotNull);
    });
  });
}
