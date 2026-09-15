import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';

abstract final class TradeMessages {
  static const tradeCreated = 'Trade gespeichert.';
  static const pointsUpdated = 'Punkte aktualisiert.';
  static const tradeDeleted = 'Trade gelöscht.';

  static const tribunalTitle = 'Trade-Tribunal';
  static const tribunalSubtitle =
      'Stimmt ab, ohne die Punkte zu kennen. Die App urteilt nicht.';
  static const fairDeal = 'Fairer Deal';
  static const voteHint = 'Wer hat den besseren Deal gemacht?';
  static const commentHint = 'Optionaler Kommentar…';
  static const castVote = 'Stimme abgeben';
  static const changeVote = 'Stimme ändern';
  static const voteSaved = 'Stimme gespeichert.';
  static const resultsTitle = 'Liga-Urteil';
  static const resultsLocked =
      'Ergebnisse erscheinen, sobald du abgestimmt hast.';
  static const yourVote = 'Deine Stimme';
  static const resolutionTitle = 'Auflösung';
  static const resolutionLocked =
      'Punkte und Bewertung erst nach deiner Abstimmung.';
  static const resolutionHint =
      'Reale Punkte nach dem Trade — getrennt vom Voting.';
  static const noManager =
      'Kein Manager-Profil gefunden. Tritt zuerst einer Liga bei.';
  static const selectOption = 'Wähle eine Option.';
  static const openTribunal = 'Zum Tribunal';

  static String forFailure(TradeFailure failure) {
    return switch (failure) {
      TradeNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      TradeNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      TradePermissionFailure() => 'Nur Liga-Admins können Trades erfassen.',
      TradeNotFoundFailure() => 'Trade-Daten wurden nicht gefunden.',
      TradeValidationFailure() =>
        'Ungültiger Trade. Beide Seiten brauchen mindestens einen Spieler '
            'und zwei unterschiedliche Manager.',
      TradeUnknownFailure(:final detail) =>
        detail == null || detail.isEmpty
            ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
            : 'Fehler beim Speichern: $detail',
    };
  }

  static String formatPts(double? value) {
    return PointsFormat.formatOrDash(value);
  }
}
