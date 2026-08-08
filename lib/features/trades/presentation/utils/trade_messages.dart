import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';

abstract final class TradeMessages {
  static const tradeCreated = 'Trade gespeichert.';
  static const pointsUpdated = 'Punkte aktualisiert.';
  static const tradeDeleted = 'Trade gelöscht.';

  static String forFailure(TradeFailure failure) {
    return switch (failure) {
      TradeNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      TradeNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      TradePermissionFailure() =>
        'Nur Liga-Admins können Trades erfassen.',
      TradeNotFoundFailure() =>
        'Trade-Daten wurden nicht gefunden.',
      TradeValidationFailure() =>
        'Ungültiger Trade. Beide Seiten brauchen mindestens einen Spieler '
            'und zwei unterschiedliche Manager.',
      TradeUnknownFailure(:final detail) => detail == null || detail.isEmpty
          ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
          : 'Fehler beim Speichern: $detail',
    };
  }

  static String formatPts(double? value) {
    if (value == null) {
      return '–';
    }
    return value.toStringAsFixed(1);
  }
}
