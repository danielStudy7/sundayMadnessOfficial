import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/core/formatting/points_format.dart';

void main() {
  group('PointsFormat', () {
    test('zeigt immer zwei Nachkommastellen', () {
      expect(PointsFormat.format(112), '112.00');
      expect(PointsFormat.format(112.4), '112.40');
      expect(PointsFormat.format(112.46), '112.46');
      expect(PointsFormat.format(0), '0.00');
    });

    test('schneidet weitere Stellen ab statt zu runden', () {
      expect(PointsFormat.format(112.349), '112.34');
      expect(PointsFormat.format(112.999), '112.99');
      expect(PointsFormat.format(-12.349), '-12.34');
    });

    test('formatiert mit deutschem Komma', () {
      expect(PointsFormat.formatDe(112.4), '112,40');
      expect(PointsFormat.formatDe(98.1), '98,10');
    });

    test('setzt Vorzeichen nur bei positiven Werten', () {
      expect(PointsFormat.formatSigned(3.8), '+3.80');
      expect(PointsFormat.formatSigned(-3.8), '-3.80');
      expect(PointsFormat.formatSigned(0), '0.00');
    });

    test('ersetzt fehlende Werte durch Gedankenstrich', () {
      expect(PointsFormat.formatOrDash(null), '–');
      expect(PointsFormat.formatOrDash(110.5), '110.50');
      expect(PointsFormat.formatSignedOrDash(null), '–');
      expect(PointsFormat.formatSignedOrDash(1.25), '+1.25');
    });
  });
}
