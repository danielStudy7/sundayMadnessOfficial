import 'dart:async';

import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this._user]) {
    _controller = StreamController<AppUser?>.broadcast(
      onListen: () => _controller.add(_user),
    );
  }

  AppUser? _user;
  late final StreamController<AppUser?> _controller;

  /// Anzeigename, der bei der Registrierung übergeben wurde — landet in der
  /// echten Implementierung als `profiles.display_name`.
  String? lastRegisteredUsername;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  void setUser(AppUser? user) {
    _user = user;
    _controller.add(_user);
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => _emitSignedIn(email: email, username: 'tester');

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String username,
    required String email,
    required String password,
  }) async {
    lastRegisteredUsername = username;
    return _emitSignedIn(email: email, username: username);
  }

  AppUser _emitSignedIn({required String email, required String username}) {
    _user = AppUser(
      id: 'test-user',
      email: email,
      username: username,
      emailVerified: true,
      roles: const {AppRole.user},
      providerIds: const ['password'],
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<AppUser> updatePassword({required String newPassword}) async {
    if (_user == null) {
      throw const AuthInvalidCredentialsFailure();
    }
    return _user!;
  }

  @override
  Future<AppUser> signInWithGoogle() => _unsupported();

  @override
  Future<AppUser> signInWithApple() => _unsupported();

  @override
  Future<AppUser> linkWithGoogle() => _unsupported();

  @override
  Future<AppUser> linkWithApple() => _unsupported();

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<AppUser> reloadCurrentUser() async {
    if (_user == null) {
      throw const AuthInvalidCredentialsFailure();
    }
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    _user = null;
    _controller.add(null);
  }

  Future<AppUser> _unsupported() {
    throw UnimplementedError('Not used in widget tests');
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
