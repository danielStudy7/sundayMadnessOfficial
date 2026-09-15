import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/failures/head_to_head_failure.dart';

abstract final class HeadToHeadMessages {
  static String forFailure(HeadToHeadFailure failure) {
    return switch (failure.messageKey) {
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' => 'Du hast keinen Zugriff auf diese Head-to-Head-Daten.',
      'notFound' =>
        'Für diese Manager wurden keine Head-to-Head-Daten gefunden.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String formatAvg(double? value) {
    return PointsFormat.formatOrDash(value);
  }

  static String formatMargin(double? value) {
    return PointsFormat.formatSignedOrDash(value);
  }

  static String formatBiggestWin({
    required String? winnerName,
    required double? margin,
  }) {
    if (winnerName == null || margin == null || margin <= 0) {
      return '–';
    }
    return '$winnerName (${formatMargin(margin)})';
  }

  static String recordLine({
    required int wins,
    required int losses,
    required int ties,
  }) {
    if (ties > 0) {
      return '$wins–$losses–$ties';
    }
    return '$wins–$losses';
  }
}
