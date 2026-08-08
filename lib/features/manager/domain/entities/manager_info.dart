/// Stammdaten eines Managers für das Profil.
class ManagerInfo {
  const ManagerInfo({
    required this.id,
    required this.displayName,
    this.fullName,
    this.avatarUrl,
    this.status = 'active',
  });

  final String id;
  final String displayName;
  final String? fullName;
  final String? avatarUrl;

  /// `active` | `ausgetreten`
  final String status;

  bool get isAusgetreten => status == 'ausgetreten';

  /// Erster Buchstabe für Avatare ohne Bild.
  String get initial {
    final name = displayName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }
}
