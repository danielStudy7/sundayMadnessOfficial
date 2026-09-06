import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/domain/failures/what_if_failure.dart';

abstract final class WhatIfMessages {
  static const title = 'Was-wäre-wenn';
  static const shareTooltip = 'Im Feed teilen';
  static const shared = 'Ergebnis im Feed geteilt.';
  static const shareFailed = 'Teilen fehlgeschlagen. Bitte erneut versuchen.';
  static const emptySeasonsTitle = 'Keine Saisons';
  static const emptySeasonsBody =
      'Importiere oder erstelle zuerst eine Saison, '
      'bevor der Was-wäre-wenn-Rechner verfügbar ist.';
  static const emptyFinalTitle = 'Noch keine finalen Regular-Season-Matchups';
  static const emptyFinalBody =
      'Sobald Regular-Season-Spieltage als final markiert sind, '
      'kannst du alternative Spielpläne vergleichen.';
  static const emptyManagersTitle = 'Keine Manager';
  static const emptyManagersBody =
      'Für diese Saison sind noch keine Manager hinterlegt.';
  static const emptySummaryTitle = 'Keine Was-wäre-wenn-Daten';
  static const emptySummaryBody =
      'Für diesen Manager liegen noch keine finalen Regular-Season-Matchups vor.';
  static const summaryTitle = 'Zusammenfassung';
  static const regularSeasonOnly = 'Nur Regular Season';
  static const matrixTitle = 'Spielplan-Matrix';
  static const chartTitle = 'Siege je Alternativ-Spielplan';
  static const actualLabel = 'Echte Bilanz';
  static const bestCaseLabel = 'Best Case';
  static const worstCaseLabel = 'Worst Case';
  static const avgLabel = 'Ø aller Spielpläne';
  static const ownScheduleLabel = 'Eigener Spielplan';
  static const managerLabel = 'Manager';
  static const seasonLabel = 'Saison';
  static const sortByWins = 'Nach Siegen';
  static const sortByName = 'Nach Name';
  static const sortByWinPct = 'Nach Win-%';

  static String record(int wins, int losses, [int ties = 0]) {
    if (ties > 0) {
      return '$wins-$losses-$ties';
    }
    return '$wins-$losses';
  }

  static String scheduleLine(String name, String record) =>
      'Mit dem Spielplan von $name: $record';

  static String narrative(WhatIfSummary summary) {
    final avgRecord = record(
      summary.avgWinsRounded,
      summary.avgLossesRounded,
      summary.actualTies,
    );
    final actualRecord = record(
      summary.actualWins,
      summary.actualLosses,
      summary.actualTies,
    );
    return 'Mit einem durchschnittlichen Spielplan hättest du '
        '$avgRecord statt $actualRecord gestanden.';
  }

  static String shareText({
    required String managerName,
    required int year,
    required WhatIfSummary summary,
  }) {
    final actual = record(
      summary.actualWins,
      summary.actualLosses,
      summary.actualTies,
    );
    final avg = record(
      summary.avgWinsRounded,
      summary.avgLossesRounded,
      summary.actualTies,
    );
    final best = '${summary.bestCaseWins} Siege';
    final worst = '${summary.worstCaseWins} Siege';
    return 'Was-wäre-wenn $year – $managerName\n'
        'Echt $actual, Ø $avg (Best $best / Worst $worst).\n'
        '${narrative(summary)}';
  }

  static String winPctLabel(double? pct) {
    if (pct == null) {
      return '–';
    }
    return '${(pct * 100).toStringAsFixed(1)} %';
  }

  static String forFailure(WhatIfFailure failure) {
    return switch (failure) {
      WhatIfNetworkFailure() =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      WhatIfNotAuthenticatedFailure() =>
        'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.',
      WhatIfPermissionFailure() =>
        'Keine Berechtigung für diese Was-wäre-wenn-Daten.',
      WhatIfNotFoundFailure() =>
        'Was-wäre-wenn-Daten wurden nicht gefunden.',
      WhatIfUnknownFailure(:final detail) => detail == null || detail.isEmpty
          ? 'Es ist ein Fehler aufgetreten. Bitte später erneut versuchen.'
          : 'Fehler: $detail',
    };
  }
}
