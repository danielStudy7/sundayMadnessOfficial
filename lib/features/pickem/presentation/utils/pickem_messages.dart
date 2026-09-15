import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';

abstract final class PickemMessages {
  static const title = 'Wochentipps';
  static const tabTips = 'Tipps';
  static const tabStandings = 'Auswertung';
  static const pickSaved = 'Tipp gespeichert.';
  static const oracleTitle = 'Orakel der Saison';
  static const createSpieltag = 'Spieltag anlegen';
  static const enterResult = 'Ergebnis eintragen';
  static const resultSaved = 'Ergebnis gespeichert.';
  static const settingsTitle = 'Tipp-Fristen';
  static const settingsSaved = 'Fristen gespeichert.';
  static const weekSettingsTitle = 'Spieltag-Fristen';
  static const weekSettingsSaved = 'Spieltag-Fristen gespeichert.';
  static const spieltagClosed = 'Spieltag abgeschlossen.';
  static const closeSpieltag = 'Spieltag abschließen';
  static const pickDeadlineLabel = 'Tipps bis';
  static const closeAtLabel = 'Abschluss';
  static const leaguePickDefault = 'Standard Tip-Frist';
  static const leagueCloseDefault = 'Standard Abschluss';
  static const tipsHint =
      'Tippe auf den erwarteten Gewinner. Tipps sind bis zur Tip-Frist änderbar.';
  static const tipsLockedHint = 'Tipps für diesen Spieltag sind gesperrt.';
  static const noPick = 'Kein Tipp';
  static const missedPickHint =
      'Nicht getippte Spiele zählen in der Auswertung als falsch.';

  static const weekdayNames = <String>[
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];

  static String weekdayName(int isoDow) {
    if (isoDow < 1 || isoDow > 7) {
      return '–';
    }
    return weekdayNames[isoDow - 1];
  }

  static String weekLabel(int week) => 'Spieltag $week';

  static String progress(int picked, int total) {
    if (total == 0) {
      return 'Keine Duelle in diesem Spieltag.';
    }
    return '$picked von $total Duellen getippt';
  }

  static String accuracyLabel(double? pct) {
    if (pct == null) {
      return '–';
    }
    return '${pct.toStringAsFixed(1)} %';
  }

  static String formatDateTime(DateTime? value) {
    if (value == null) {
      return '–';
    }
    final local = value.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d.$m.${local.year}, $h:$min';
  }

  static String formatTimeOfDay(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String percentLabel(double share) {
    return '${(share * 100).round()} %';
  }

  /// Dezimale Quote, z. B. `1.45`.
  static String oddsLabel(double? odds) {
    if (odds == null) {
      return '–';
    }
    return odds.toStringAsFixed(2);
  }

  static String communityPicksLabel(int total) {
    if (total == 0) {
      return 'Noch keine Tipps';
    }
    return '$total ${total == 1 ? 'Tipp' : 'Tipps'} (anonym)';
  }

  static String leagueDefaultSummary({
    required int dow,
    required int hour,
    required int minute,
  }) {
    return '${weekdayName(dow)} ${formatTimeOfDay(hour, minute)}';
  }

  static String forFailure(PickemFailure failure) {
    return switch (failure) {
      PickemNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      PickemNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      PickemPermissionFailure() =>
        'Nur Liga-Admins können Fristen und Abschlüsse verwalten.',
      PickemClosedFailure() =>
        'Die Tip-Frist ist abgelaufen oder der Spieltag ist geschlossen.',
      PickemNotFoundFailure() => 'Pick\'em-Daten wurden nicht gefunden.',
      PickemValidationFailure() => 'Ungültige Eingabe. Bitte Angaben prüfen.',
      PickemUnknownFailure(:final detail) =>
        detail == null || detail.isEmpty
            ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
            : 'Fehler: $detail',
    };
  }
}
