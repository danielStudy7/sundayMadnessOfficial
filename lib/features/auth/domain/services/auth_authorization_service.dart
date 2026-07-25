import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';

/// Authorization hooks for future RBAC — no UI, injectable in features later.
class AuthAuthorizationService {
  const AuthAuthorizationService();

  bool isAuthenticated(AppUser? user) => user != null;

  bool hasRole(AppUser user, AppRole role) => user.roles.contains(role);

  bool hasAnyRole(AppUser user, Set<AppRole> roles) =>
      user.roles.intersection(roles).isNotEmpty;

  bool hasPermission(AppUser user, String permission) =>
      user.permissions.contains(permission);

  bool canAccessAdmin(AppUser user) => hasRole(user, AppRole.admin);
}
