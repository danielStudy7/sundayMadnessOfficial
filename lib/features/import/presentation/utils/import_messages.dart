import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';

abstract final class ImportMessages {
  static String forFailure(ImportFailure failure) {
    final base = switch (failure.messageKey) {
      'permission' =>
        'Nur Owner und Admins dürfen Saison-Daten importieren.',
      'cancelled' => 'Import abgebrochen.',
      'invalidFile' =>
        'Die Datei konnte nicht gelesen werden. Bitte eine gültige '
            '.xlsx im Privat2-Format wählen.',
      'missingExternalId' =>
        'Für den Sleeper-Sync fehlt die external_id (Sleeper league_id) '
            'an der Liga.',
      'sleeper' =>
        'Sleeper-Sync fehlgeschlagen. Bitte external_id und Verbindung prüfen.',
      'sleeperNotDeployed' =>
        'Die Edge Function import_sleeper ist nicht deployed. '
            'Bitte einmal deployen: supabase functions deploy import_sleeper',
      'network' =>
        'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
      _ => 'Import fehlgeschlagen. Bitte später erneut versuchen.',
    };

    final detail = failure.detail?.trim();
    if (detail == null || detail.isEmpty) {
      return base;
    }
    return '$base\n$detail';
  }

  static String success(int seasonCount, int managerCount) {
    return '$seasonCount Saisons und $managerCount Manager importiert.';
  }

  static String sleeperSuccess({
    required int seasonCount,
    required int matchupCount,
    required int managerCount,
    int tradeCount = 0,
  }) {
    final trades = tradeCount > 0 ? ', $tradeCount Trades' : '';
    return 'Sleeper-Sync: $seasonCount Saisons, $matchupCount Matchups, '
        '$managerCount Manager$trades.';
  }
}
