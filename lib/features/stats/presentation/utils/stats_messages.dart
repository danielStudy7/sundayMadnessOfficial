import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/stats/domain/failures/stats_failure.dart';

abstract final class StatsMessages {
  static String forFailure(StatsFailure failure) {
    return switch (failure.messageKey) {
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' => 'Du hast keinen Zugriff auf diese Liga-Statistiken.',
      'notFound' => 'Für diese Liga wurden keine Statistik-Daten gefunden.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String formatScore(double value, {int fractionDigits = 1}) {
    return value.toStringAsFixed(fractionDigits);
  }

  static String formatPct(double value) {
    return '${(value * 100).toStringAsFixed(1)} %';
  }

  static String formatLuck(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(3)}';
  }

  static String formatPpg(double value) {
    return PointsFormat.format(value);
  }

  static String formatPoints(double value) {
    return PointsFormat.format(value);
  }

  static String formatOptionalPct(double? value) {
    return value == null ? '–' : formatPct(value);
  }

  static String formatOptionalPpg(double? value) {
    return value == null ? '–' : formatPpg(value);
  }

  static String formatDiff(double value) {
    return PointsFormat.formatSigned(value);
  }
}
