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

  Future<AppUser> signInWithGoogle();

  Future<AppUser> signInWithApple();

  /// Links Google to the signed-in account when Firebase allows it.
  Future<AppUser> linkWithGoogle();

  /// Links Apple to the signed-in account when Firebase allows it.
  Future<AppUser> linkWithApple();

  Future<void> sendEmailVerification();

  Future<AppUser> reloadCurrentUser();

  Future<void> signOut();

  /// Löscht das Firebase-Konto (App-Store-Anforderung bei Registrierung).
  Future<void> deleteAccount();
}
