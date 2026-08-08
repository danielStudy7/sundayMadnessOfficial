abstract interface class ProfileRepository {
  /// Legt `profiles` für den angemeldeten User an, falls die Zeile fehlt.
  ///
  /// Ein bestehendes Profil bleibt unverändert — [displayName] überschreibt
  /// also niemals einen bereits gepflegten Anzeigenamen.
  Future<void> ensureProfile({
    required String userId,
    String? displayName,
  });
}
