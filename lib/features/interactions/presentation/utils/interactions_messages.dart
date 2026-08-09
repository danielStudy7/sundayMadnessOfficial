import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';

abstract final class InteractionsMessages {
  static const rivalryUpcomingTitle = 'Dein nächstes Duell';
  static const rivalryFallbackTitle = 'Dein ärgster Rivale';
  static const rivalryEmpty = 'Noch keine Rivalität mit Historie.';
  static const factTitle = 'Fakt des Tages';
  static const factRefreshTooltip = 'Neuen Fakt würfeln';

  static String recordLabel({
    required int wins,
    required int losses,
    required String opponentName,
  }) {
    if (wins > losses) {
      return '$wins-$losses für dich';
    }
    if (losses > wins) {
      return '$losses-$wins für $opponentName';
    }
    return '$wins-$wins';
  }

  static String avgPointsLine({
    required double avgPf,
    required double avgPa,
  }) {
    return 'Ø Punkte: ${formatPts(avgPf)} / ${formatPts(avgPa)}';
  }

  static String lastMeetingLine({
    required int year,
    required int week,
    required double pf,
    required double pa,
  }) {
    return 'zuletzt $year, Woche $week: ${formatPts(pf)} : ${formatPts(pa)}';
  }

  static String upcomingWeekLabel(int week) => 'Woche $week';

  static String formatPts(double value) {
    final raw = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    return raw.replaceAll('.', ',');
  }

  static String forFailure(InteractionsFailure failure) {
    return switch (failure) {
      InteractionsNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen.',
      InteractionsNotAuthenticatedFailure() =>
        'Bitte erneut anmelden.',
      InteractionsPermissionFailure() =>
        'Keine Berechtigung für diese Daten.',
      InteractionsNotFoundFailure() =>
        'Daten nicht gefunden.',
      InteractionsUnknownFailure(:final detail) =>
        detail == null || detail.isEmpty
            ? 'Etwas ist schiefgelaufen.'
            : 'Etwas ist schiefgelaufen: $detail',
    };
  }
}
