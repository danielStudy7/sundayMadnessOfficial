import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';

/// App-wide user model decoupled from Firebase / backend DTOs.
class AppUser {
  const AppUser({
    required this.id,
    this.email,
    this.username,
    this.emailVerified = false,
    this.roles = const {AppRole.user},
    this.permissions = const {},
    this.providerIds = const [],
  });

  final String id;
  final String? email;

  /// Display / profile identifier (registration username or SSO display name).
  final String? username;
  final bool emailVerified;
  final Set<AppRole> roles;

  /// Placeholder for fine-grained RBAC (custom claims, Firestore, etc.).
  final Set<String> permissions;

  /// Linked auth providers, e.g. `password`, `google.com`, `apple.com`.
  final List<String> providerIds;

  String get displayLabel {
    if (username != null && username!.trim().isNotEmpty) {
      return username!.trim();
    }
    if (email != null && email!.trim().isNotEmpty) {
      return email!.trim();
    }
    return id;
  }

  bool get hasPasswordProvider => providerIds.contains('password');

  AppUser copyWith({
    String? id,
    String? email,
    String? username,
    bool? emailVerified,
    Set<AppRole>? roles,
    Set<String>? permissions,
    List<String>? providerIds,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      emailVerified: emailVerified ?? this.emailVerified,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
      providerIds: providerIds ?? this.providerIds,
    );
  }
}
