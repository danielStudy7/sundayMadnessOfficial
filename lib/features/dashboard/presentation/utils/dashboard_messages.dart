import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/failures/dashboard_failure.dart';

abstract final class DashboardMessages {
  static String forFailure(DashboardFailure failure) {
    return switch (failure.messageKey) {
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' => 'Du hast keinen Zugriff auf diese Liga-Daten.',
      'notFound' => 'Für diese Liga wurden keine Dashboard-Daten gefunden.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String formatValue(double value, {int fractionDigits = 1}) {
    return value.toStringAsFixed(fractionDigits);
  }

  static String formatPoints(double value) {
    return PointsFormat.format(value);
  }

  static String formatHighlight(DashboardHighlight highlight) {
    final value = highlight.value;
    final label = highlight.valueLabel;
    if (value == null || label == null) {
      return ' ';
    }
    final formatted = label == 'Score'
        ? formatValue(value)
        : formatPoints(value);
    return '$formatted $label';
  }
}
