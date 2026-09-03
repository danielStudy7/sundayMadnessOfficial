/// Selbstauskunft/Datenübertragbarkeit nach Art. 15 und 20 DSGVO.
abstract interface class DataExportRepository {
  /// Liefert alle personenbezogenen Daten des angemeldeten Users als JSON.
  Future<String> exportMyDataAsJson();
}

/// Der Export ist fehlgeschlagen; [messageKey] wird in der Presentation-Ebene
/// auf deutschen Text abgebildet.
final class DataExportFailure implements Exception {
  const DataExportFailure(this.messageKey);

  final String messageKey;
}
