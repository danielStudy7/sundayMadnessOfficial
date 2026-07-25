import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/services/auth_authorization_service.dart';

void main() {
  const service = AuthAuthorizationService();
  const user = AppUser(
    id: '1',
    roles: {AppRole.user, AppRole.moderator},
    permissions: {'events.read'},
  );

  test('hasRole detects assigned roles', () {
    expect(service.hasRole(user, AppRole.moderator), isTrue);
    expect(service.hasRole(user, AppRole.admin), isFalse);
  });

  test('hasPermission reads permission set', () {
    expect(service.hasPermission(user, 'events.read'), isTrue);
    expect(service.hasPermission(user, 'events.write'), isFalse);
  });
}
