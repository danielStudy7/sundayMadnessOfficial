import 'package:sunday_madness_official/features/leagues/domain/entities/manager_status.dart';

/// Stat-Entität aus `managers`. `userId` ist null, solange ein historischer
/// Manager noch mit keinem Login verknüpft ist.
class LeagueManager {
  const LeagueManager({
    required this.id,
    required this.displayName,
    this.userId,
    this.fullName,
    this.avatarUrl,
    this.status = ManagerStatus.active,
  });

  final String id;
  final String displayName;
  final String? userId;
  final String? fullName;
  final String? avatarUrl;
  final ManagerStatus status;

  bool get isActive => status.isActive;

  bool get hasLogin => userId != null;

  /// Erster Buchstabe für Avatare ohne Bild.
  String get initial {
    final name = displayName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }
}
