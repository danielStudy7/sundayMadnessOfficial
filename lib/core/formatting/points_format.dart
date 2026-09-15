/// Einheitliche Anzeige von Fantasy-Punkten.
///
/// Immer zwei Nachkommastellen. Weitere Stellen werden abgeschnitten,
/// niemals gerundet (`112.349` → `112.34`, nicht `112.35`).
abstract final class PointsFormat {
  static const int fractionDigits = 2;

  static String format(double value) => _format(value, decimalSeparator: '.');

  /// Wie [format], mit Komma als Dezimaltrenner.
  static String formatDe(double value) => _format(value, decimalSeparator: ',');

  static String formatOrDash(double? value) {
    if (value == null) {
      return '–';
    }
    return format(value);
  }

  static String formatSigned(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${format(value)}';
  }

  static String formatSignedOrDash(double? value) {
    if (value == null) {
      return '–';
    }
    return formatSigned(value);
  }

  static String _format(double value, {required String decimalSeparator}) {
    if (!value.isFinite) {
      return value.toString();
    }

    final negative = value < 0;
    // Zwölf Stellen fangen Binär-Artefakte ab, bevor auf zwei Stellen
    // gekürzt wird — ohne die dritte Stelle aufzurunden.
    final absText = value.abs().toStringAsFixed(12);
    final dot = absText.indexOf('.');
    final whole = dot < 0 ? absText : absText.substring(0, dot);
    var fraction = dot < 0 ? '' : absText.substring(dot + 1);
    if (fraction.length > fractionDigits) {
      fraction = fraction.substring(0, fractionDigits);
    } else {
      fraction = fraction.padRight(fractionDigits, '0');
    }
    return '${negative ? '-' : ''}$whole$decimalSeparator$fraction';
  }
}
