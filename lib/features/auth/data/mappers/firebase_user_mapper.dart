import 'package:firebase_auth/firebase_auth.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';

abstract final class FirebaseUserMapper {
  static Future<AppUser> fromFirebaseUser(User user) async {
    final tokenResult = await user.getIdTokenResult();
    final claims = tokenResult.claims ?? {};

    return AppUser(
      id: user.uid,
      email: user.email,
      username: _resolveUsername(user),
      emailVerified: user.emailVerified,
      roles: _parseRoles(claims['roles']),
      permissions: _parsePermissions(claims['permissions']),
      providerIds: user.providerData.map((p) => p.providerId).toList(),
    );
  }

  static String? _resolveUsername(User user) {
    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    return null;
  }

  static Set<AppRole> _parseRoles(Object? raw) {
    if (raw == null) {
      return const {AppRole.user};
    }

    final roles = <AppRole>{};
    if (raw is String) {
      final parsed = AppRole.tryParse(raw);
      if (parsed != null) {
        roles.add(parsed);
      }
    } else if (raw is Iterable) {
      for (final item in raw) {
        if (item is String) {
          final parsed = AppRole.tryParse(item);
          if (parsed != null) {
            roles.add(parsed);
          }
        }
      }
    }

    if (roles.isEmpty) {
      roles.add(AppRole.user);
    }
    return roles;
  }

  static Set<String> _parsePermissions(Object? raw) {
    if (raw is! Iterable) {
      return const {};
    }
    return raw.whereType<String>().map((p) => p.trim()).where((p) => p.isNotEmpty).toSet();
  }
}
