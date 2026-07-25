import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:sunday_madness_official/core/config/app_config.dart';
import 'package:sunday_madness_official/features/auth/data/local/auth_session_store.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/auth_exception_mapper.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/firebase_user_mapper.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    AuthSessionStore? sessionStore,
    AppConfig? config,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _sessionStore = sessionStore ?? AuthSessionStore(),
        _config = config ?? AppConfig.instance,
        _googleSignIn = googleSignIn ??
            GoogleSignIn(
              clientId: _clientIdForGoogle(config ?? AppConfig.instance),
              scopes: const ['email', 'profile'],
            );

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final AuthSessionStore _sessionStore;
  final AppConfig _config;

  AppUser? _cachedUser;

  static String? _clientIdForGoogle(AppConfig config) {
    if (config.googleWebClientId.isEmpty) {
      return null;
    }
    return config.googleWebClientId;
  }

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        _cachedUser = null;
        return null;
      }
      final appUser = await FirebaseUserMapper.fromFirebaseUser(user);
      _cachedUser = appUser;
      await _sessionStore.rememberUserId(appUser.id);
      return appUser;
    });
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _requireMappedUser(credential.user);
    });
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String username,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthUnknownFailure();
      }

      await user.updateDisplayName(username.trim());
      await user.sendEmailVerification();
      await user.reload();
      return _requireMappedUser(_firebaseAuth.currentUser);
    });
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return _guard(() => _firebaseAuth.sendPasswordResetEmail(email: email.trim()));
  }

  @override
  Future<AppUser> signInWithGoogle() {
    return _guard(() async {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthCancelledFailure();
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _firebaseAuth.signInWithCredential(credential);
      return _requireMappedUser(result.user);
    });
  }

  @override
  Future<AppUser> signInWithApple() {
    return _guard(() async {
      final rawNonce = _generateNonce();
      final nonce = _sha256OfString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      final result = await _firebaseAuth.signInWithCredential(oauthCredential);
      final user = result.user;
      if (user == null) {
        throw const AuthUnknownFailure();
      }

      final givenName = appleCredential.givenName;
      final familyName = appleCredential.familyName;
      if ((user.displayName == null || user.displayName!.isEmpty) &&
          (givenName != null || familyName != null)) {
        final displayName = [givenName, familyName]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' ');
        if (displayName.isNotEmpty) {
          await user.updateDisplayName(displayName);
          await user.reload();
        }
      }

      return _requireMappedUser(_firebaseAuth.currentUser);
    });
  }

  @override
  Future<AppUser> linkWithGoogle() {
    return _linkProvider(() async {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthCancelledFailure();
      }
      final googleAuth = await googleUser.authentication;
      return GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
    });
  }

  @override
  Future<AppUser> linkWithApple() {
    return _linkProvider(() async {
      final rawNonce = _generateNonce();
      final nonce = _sha256OfString(rawNonce);
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );
      return OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );
    });
  }

  Future<AppUser> _linkProvider(
    Future<AuthCredential> Function() credentialBuilder,
  ) {
    return _guard(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthInvalidCredentialsFailure();
      }
      final credential = await credentialBuilder();
      await user.linkWithCredential(credential);
      await user.reload();
      return _requireMappedUser(_firebaseAuth.currentUser);
    });
  }

  @override
  Future<void> sendEmailVerification() {
    return _guard(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthInvalidCredentialsFailure();
      }
      await user.sendEmailVerification();
    });
  }

  @override
  Future<AppUser> reloadCurrentUser() {
    return _guard(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthInvalidCredentialsFailure();
      }
      await user.reload();
      return _requireMappedUser(_firebaseAuth.currentUser);
    });
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
    await _sessionStore.clear();
    _cachedUser = null;
  }

  @override
  Future<void> deleteAccount() {
    return _guard(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthInvalidCredentialsFailure();
      }
      await user.delete();
      await _googleSignIn.signOut();
      await _sessionStore.clear();
      _cachedUser = null;
    });
  }

  Future<AppUser> _requireMappedUser(User? user) async {
    if (user == null) {
      throw const AuthUnknownFailure();
    }
    final mapped = await FirebaseUserMapper.fromFirebaseUser(user);
    _cachedUser = mapped;
    await _sessionStore.rememberUserId(mapped.id);
    return mapped;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    if (!_config.isFirebaseConfigured) {
      throw const AuthConfigurationFailure();
    }
    try {
      return await action();
    } on AuthFailure {
      rethrow;
    } catch (error) {
      throw AuthExceptionMapper.map(error);
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256OfString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
