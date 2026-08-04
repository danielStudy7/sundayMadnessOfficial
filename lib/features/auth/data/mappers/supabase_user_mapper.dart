import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';

abstract final class SupabaseUserMapper {
  static AppUser fromSupabaseUser(User user) {
    final userMetadata = user.userMetadata ?? const <String, dynamic>{};
    final appMetadata = user.appMetadata;

    return AppUser(
      id: user.id,
      email: user.email,
      username: _resolveUsername(userMetadata),
      emailVerified: user.emailConfirmedAt != null,
      roles: _parseRoles(appMetadata['roles']),
      permissions: _parsePermissions(appMetadata['permissions']),
      providerIds: _resolveProviderIds(user),
    );
  }

  static String? _resolveUsername(Map<String, dynamic> userMetadata) {
    for (final key in const ['username', 'full_name', 'name']) {
      final value = userMetadata[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  /// Supabase nennt den Passwort-Provider `email`; die App verwendet
  /// `password` (siehe [AppUser.hasPasswordProvider]).
  static List<String> _resolveProviderIds(User user) {
    final providers = <String>{};

    final identities = user.identities;
    if (identities != null) {
      for (final identity in identities) {
        final provider = identity.provider;
        if (provider.isNotEmpty) {
          providers.add(provider);
        }
      }
    }

    if (providers.isEmpty) {
      final rawProviders = user.appMetadata['providers'];
      if (rawProviders is Iterable) {
        providers.addAll(rawProviders.whereType<String>());
      } else {
        final provider = user.appMetadata['provider'];
        if (provider is String && provider.isNotEmpty) {
          providers.add(provider);
        }
      }
    }

    return providers
        .map((provider) => provider == 'email' ? 'password' : provider)
        .toList();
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
    return raw
        .whereType<String>()
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toSet();
  }
}
