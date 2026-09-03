import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmailAndPassword({
    required String username,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({required String email});

  /// Setzt das Passwort des angemeldeten Users neu — auch wenn die Session
  /// aus einem Recovery-Link stammt.
  Future<AppUser> updatePassword({required String newPassword});

  Future<AppUser> signInWithGoogle();

  Future<AppUser> signInWithApple();

  /// Links Google to the signed-in account when the backend allows it.
  Future<AppUser> linkWithGoogle();

  /// Links Apple to the signed-in account when the backend allows it.
  Future<AppUser> linkWithApple();

  Future<void> sendEmailVerification();

  Future<AppUser> reloadCurrentUser();

  Future<void> signOut();

  /// Löscht das Konto beim Auth-Backend (App-Store-Anforderung bei Registrierung).
  Future<void> deleteAccount();
}
