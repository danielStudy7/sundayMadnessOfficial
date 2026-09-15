import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/manager/domain/failures/manager_failure.dart';

abstract final class ManagerMessages {
  static const avatarUpdated = 'Avatar aktualisiert.';
  static const avatarCleared = 'Avatar entfernt.';

  static String forFailure(ManagerFailure failure) {
    return switch (failure.messageKey) {
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      'notAuthenticated' =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      'permission' => 'Du hast keinen Zugriff auf dieses Manager-Profil.',
      'notFound' => 'Dieser Manager wurde nicht gefunden.',
      'invalidAvatar' =>
        'Ungültiges Bild. Bitte JPG, PNG oder WebP bis 2 MB wählen.',
      _ => 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.',
    };
  }

  static String formatPts(double value) {
    return PointsFormat.format(value);
  }

  static String formatPct(double? value) {
    if (value == null) {
      return '–';
    }
    return '${(value * 100).toStringAsFixed(1)} %';
  }

  static String formatPpg(double? value) {
    if (value == null) {
      return '–';
    }
    return PointsFormat.format(value);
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
