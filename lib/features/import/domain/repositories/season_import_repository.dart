import 'package:sunday_madness_official/features/import/domain/entities/workbook_data.dart';

/// Importiert historische Saison-Summen in eine bestehende Liga.
/// Alle Methoden werfen bei Fehlern eine [ImportFailure].
abstract interface class SeasonImportRepository {
  /// Parst [bytes] (xlsx) und schreibt Manager/Saisons/Entries in [leagueId].
  Future<SeasonImportResult> importExcel({
    required String leagueId,
    required List<int> bytes,
  });
}
