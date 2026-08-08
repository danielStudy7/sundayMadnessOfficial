/// Stat-Entität aus `managers`. `userId` ist null, solange ein historischer
/// Manager noch mit keinem Login verknüpft ist.
class LeagueManager {
  const LeagueManager({
    required this.id,
    required this.displayName,
    this.userId,
    this.fullName,
    this.avatarUrl,
    this.isActive = true,
  });

  final String id;
  final String displayName;
  final String? userId;
  final String? fullName;
  final String? avatarUrl;
  final bool isActive;

  bool get hasLogin => userId != null;

  /// Erster Buchstabe für Avatare ohne Bild.
  String get initial {
    final name = displayName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }
}
