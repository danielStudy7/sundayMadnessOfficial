/// Anbieterangaben für die Datenschutzerklärung.
///
/// **Vor der Veröffentlichung ausfüllen.** Solange hier Platzhalter stehen,
/// weist die Datenschutzerklärung sichtbar darauf hin, statt einen erfundenen
/// Verantwortlichen zu nennen.
abstract final class LegalInfo {
  /// Name der verantwortlichen Person oder des Unternehmens.
  static const String providerName = 'TODO: Vorname Nachname';

  /// Straße und Hausnummer.
  static const String street = 'TODO: Straße und Hausnummer';

  /// Postleitzahl und Ort.
  static const String city = 'TODO: PLZ und Ort';

  static const String country = 'Deutschland';

  /// Kontaktadresse für Nutzer- und Datenschutzanfragen.
  static const String email = 'TODO: kontakt@deine-domain.de';

  /// Region des Supabase-Projekts — gehört in die Datenschutzerklärung, weil
  /// sie über einen Drittlandtransfer entscheidet.
  static const String hostingRegion = 'EU (Frankfurt, AWS eu-central-1)';

  /// Mindestalter für die Nutzung. Unter 16 verlangt Art. 8 DSGVO die
  /// Einwilligung der Erziehungsberechtigten.
  static const int minimumAge = 16;

  /// Stand der Rechtstexte, wird auf den Seiten angezeigt.
  static const String lastUpdated = 'September 2026';

  /// Jahr für den Copyright-Hinweis auf der Lizenzseite.
  static const int copyrightYear = 2026;

  static bool _isPlaceholder(String value) => value.startsWith('TODO:');

  /// Ob die Anbieterangaben vollständig eingetragen sind.
  static bool get isConfigured =>
      !_isPlaceholder(providerName) &&
      !_isPlaceholder(street) &&
      !_isPlaceholder(city) &&
      !_isPlaceholder(email);
}
