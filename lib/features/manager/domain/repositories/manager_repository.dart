import 'package:sunday_madness_official/features/manager/domain/entities/manager_profile.dart';

/// Alle Methoden werfen bei Fehlern eine [ManagerFailure].
abstract interface class ManagerRepository {
  /// Profil inkl. Trophy Room, All-Time-Stats und Rangverlauf.
  Future<ManagerProfile> fetchProfile(String managerId);

  /// Eigenes Avatar hochladen; liefert die neue öffentliche URL.
  Future<String> uploadAvatar({
    required List<int> bytes,
    required String contentType,
  });

  /// Eigenes Avatar entfernen (`managers.avatar_url` → null).
  Future<void> clearAvatar();
}
