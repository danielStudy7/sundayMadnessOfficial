import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';

abstract final class MatchupMessages {
  static const spieltagCreated = 'Spieltag gespeichert.';
  static const spieltagUpdated = 'Spieltag aktualisiert.';
  static const matchupFinalized = 'Ergebnis gespeichert.';
  static const matchupDeleted = 'Matchup gelöscht.';
  static const spieltagDeleted = 'Spieltag gelöscht.';
  static const pickSaved = 'Tipp gespeichert.';
  static const title = 'Spieltage';
  static const createSpieltag = 'Spieltag';
  static const createSpieltagTitle = 'Spieltag anlegen';
  static const editSpieltagTitle = 'Spieltag bearbeiten';
  static const openMatchup = 'Offen';
  static const finalMatchup = 'Final';
  static const playoff = 'Playoff';
  static const consolation = 'Consolation';
  static const predictionsTitle = 'Prognose';
  static const predictionsHint =
      'Tippe auf den erwarteten Gewinner. Der andere gilt als Verlierer.';
  static const rivalryTitle = 'Rivalität';
  static const h2hTitle = 'Head-to-Head';
  static const noHistory = 'Noch keine gemeinsamen Spiele.';
  static const enterResult = 'Ergebnis eintragen';
  static const syncSleeper = 'Sleeper-Sync';
  static const pairHint =
      'Tippe nacheinander auf zwei Manager, um ein Matchup zu bilden. '
      'Jeder Manager darf nur einmal vorkommen.';
  static const partialPairHint =
      'Du musst nicht alle Manager zuordnen — fehlende Paare '
      'kannst du später ergänzen.';
  static const allPaired = 'Alle Manager sind gepaart.';
  static const needEvenManagers =
      'Für einen vollständigen Spieltag brauchst du eine gerade Anzahl Manager.';

  static String weekLabel(int week) => 'Spieltag $week';

  static String scoreLine(double home, double away) =>
      '${formatPts(home)} : ${formatPts(away)}';

  static String formatPts(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  static String recordLine({
    required int homeWins,
    required int awayWins,
    required int ties,
  }) {
    if (ties > 0) {
      return '$homeWins–$awayWins–$ties';
    }
    return '$homeWins–$awayWins';
  }

  static String forFailure(MatchupFailure failure) {
    return switch (failure) {
      MatchupNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      MatchupNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      MatchupPermissionFailure() =>
        'Nur Liga-Admins können Spieltage verwalten.',
      MatchupNotFoundFailure() =>
        'Matchup-Daten wurden nicht gefunden.',
      MatchupValidationFailure() =>
        'Ungültiger Spieltag. Mindestens eine Paarung, '
            'kein Manager doppelt, Tipps nur auf Home oder Away.',
      MatchupUnknownFailure(:final detail) => detail == null || detail.isEmpty
          ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
          : 'Fehler: $detail',
    };
  }
}
