import 'package:sunday_madness_official/core/formatting/points_format.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';

abstract final class SeasonMessages {
  static const title = 'Saisons';
  static const createTitle = 'Saison anlegen';
  static const detailTitle = 'Saison';
  static const created = 'Saison angelegt.';
  static const updated = 'Saison gespeichert.';
  static const deleted = 'Saison gelöscht.';
  static const participantAdded = 'Teilnehmer hinzugefügt.';
  static const participantRemoved = 'Teilnehmer entfernt.';
  static const entryUpdated = 'Tabelle aktualisiert.';
  static const standingsRecomputed = 'Tabelle aus Matchups berechnet.';
  static const managerCreated = 'Manager angelegt.';
  static const yearLabel = 'Jahr';
  static const gamesLabel = 'Regular-Season-Spiele';
  static const completeLabel = 'Saison abgeschlossen';
  static const participantsLabel = 'Teilnehmer';
  static const championLabel = 'Champion';
  static const runnerUpLabel = 'Vize';
  static const toiletLabel = 'Toilet Bowl';
  static const noneHonor = '—';
  static const addParticipant = 'Teilnehmer';
  static const createManager = 'Manager anlegen';
  static const recomputeStandings = 'Tabelle aus Matchups';
  static const openMatchups = 'Spieltage';
  static const deleteSeason = 'Saison löschen';
  static const save = 'Speichern';
  static const emptyTitle = 'Keine Saisons';
  static const emptyBody =
      'Lege eine Saison manuell an — auch für vergangene Jahre — '
      'oder importiere Daten per Excel bzw. Sleeper.';
  static const manageSeasons = 'Saisons verwalten';
  static const createSeasonCta = 'Saison anlegen';
  static const addParticipantsCta = 'Teilnehmer anlegen';

  static String formatPts(double value) {
    return PointsFormat.format(value);
  }

  static String yearBadge(int year, {required bool isComplete}) {
    return isComplete ? '$year' : '$year · läuft';
  }

  static String deleteConfirm(int year) =>
      'Saison $year wirklich löschen? Spieltage, Tabelle und Trades '
      'dieser Saison werden mitgelöscht.';

  static String forFailure(SeasonFailure failure) {
    return switch (failure) {
      SeasonNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      SeasonNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      SeasonPermissionFailure() =>
        'Nur Owner und Admins können Saisons pflegen.',
      SeasonNotFoundFailure() => 'Saison wurde nicht gefunden.',
      SeasonDuplicateYearFailure() =>
        'Für dieses Jahr gibt es in der Liga bereits eine Saison.',
      SeasonDuplicateManagerFailure() =>
        'Ein Manager mit diesem Namen existiert bereits.',
      SeasonParticipantInUseFailure() =>
        'Der Manager hat Matchups in dieser Saison und kann nicht '
            'entfernt werden.',
      SeasonValidationFailure() =>
        'Ungültige Angaben. Jahr 2000–2100, mindestens ein Regular-Season-'
            'Spiel, keine negativen Werte.',
      SeasonUnknownFailure(:final detail) =>
        detail == null || detail.isEmpty
            ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
            : 'Fehler: $detail',
    };
  }
}
