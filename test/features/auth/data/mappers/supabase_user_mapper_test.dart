import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/supabase_user_mapper.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';

User _buildUser({
  Map<String, dynamic>? userMetadata,
  Map<String, dynamic>? appMetadata,
  String? emailConfirmedAt,
  List<Map<String, dynamic>>? identities,
}) {
  return User.fromJson({
    'id': 'user-1',
    'aud': 'authenticated',
    'email': 'test@example.com',
    'created_at': '2026-01-01T00:00:00Z',
    'email_confirmed_at': emailConfirmedAt,
    'user_metadata': userMetadata ?? {},
    'app_metadata': appMetadata ?? {},
    'identities': identities ?? [],
  })!;
}

Map<String, dynamic> _identity(String provider) {
  return {
    'id': 'identity-$provider',
    'identity_id': 'identity-$provider',
    'user_id': 'user-1',
    'provider': provider,
    'identity_data': <String, dynamic>{},
  };
}

void main() {
  test('maps basic fields and username from user_metadata', () {
    final user = _buildUser(
      userMetadata: {'username': ' Dani '},
      emailConfirmedAt: '2026-01-02T00:00:00Z',
    );

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.id, 'user-1');
    expect(appUser.email, 'test@example.com');
    expect(appUser.username, 'Dani');
    expect(appUser.emailVerified, isTrue);
  });

  test('unconfirmed email maps to emailVerified false', () {
    final user = _buildUser();

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.emailVerified, isFalse);
    expect(appUser.username, isNull);
  });

  test('falls back to full_name for SSO users without username', () {
    final user = _buildUser(userMetadata: {'full_name': 'Max Mustermann'});

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.username, 'Max Mustermann');
  });

  test('normalizes email provider to password', () {
    final user = _buildUser(
      identities: [_identity('email'), _identity('google')],
    );

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.providerIds, containsAll(['password', 'google']));
    expect(appUser.hasPasswordProvider, isTrue);
  });

  test('falls back to app_metadata providers without identities', () {
    final user = _buildUser(
      appMetadata: {
        'provider': 'apple',
        'providers': ['apple'],
      },
    );

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.providerIds, ['apple']);
    expect(appUser.hasPasswordProvider, isFalse);
  });

  test('parses roles and permissions from app_metadata', () {
    final user = _buildUser(
      appMetadata: {
        'roles': ['admin', 'unknown-role'],
        'permissions': ['events.read', ' ', 'events.write'],
      },
    );

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.roles, {AppRole.admin});
    expect(appUser.permissions, {'events.read', 'events.write'});
  });

  test('defaults to user role without app_metadata roles', () {
    final user = _buildUser();

    final appUser = SupabaseUserMapper.fromSupabaseUser(user);

    expect(appUser.roles, {AppRole.user});
    expect(appUser.permissions, isEmpty);
  });
}
