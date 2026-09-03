import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/supabase_client.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/auth_exception_mapper.dart';
import 'package:sunday_madness_official/features/auth/data/mappers/supabase_user_mapper.dart';
import 'package:sunday_madness_official/features/auth/data/supabase/supabase_profile_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/auth_repository.dart';
import 'package:sunday_madness_official/features/auth/domain/repositories/profile_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
    ProfileRepository? profileRepository,
    Env? config,
  }) : _clientOverride = client,
       _profileRepository =
           profileRepository ?? SupabaseProfileRepository(client: client),
       _config = config ?? Env.instance,
       _googleSignIn =
           googleSignIn ?? _defaultGoogleSignIn(config ?? Env.instance);

  /// Google Sign-In unterscheidet sich zwischen Web und den nativen
  /// Plattformen: im Browser läuft der Flow direkt gegen die Web-Client-ID,
  /// und `serverClientId` wird dort nicht unterstützt. Native Builds brauchen
  /// umgekehrt die plattformeigene Client-ID plus die Web-Client-ID als
  /// `serverClientId`, damit Supabase das ID-Token verifizieren kann.
  static GoogleSignIn _defaultGoogleSignIn(Env config) {
    if (kIsWeb) {
      return GoogleSignIn(
        clientId: _nullIfEmpty(config.googleWebClientId),
        scopes: const ['email', 'profile'],
      );
    }
    return GoogleSignIn(
      clientId: _nullIfEmpty(config.googleIosClientId),
      serverClientId: _nullIfEmpty(config.googleWebClientId),
      scopes: const ['email', 'profile'],
    );
  }

  final SupabaseClient? _clientOverride;
  final GoogleSignIn _googleSignIn;
  final ProfileRepository _profileRepository;
  final Env _config;

  AppUser? _cachedUser;

  /// Lazy, damit `Supabase.instance` erst nach `Supabase.initialize`
  /// angefasst wird (siehe bootstrap).
  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  GoTrueClient get _auth => _client.auth;

  static String? _nullIfEmpty(String value) => value.isEmpty ? null : value;

  @override
  AppUser? get currentUser {
    final cached = _cachedUser;
    if (cached != null) {
      return cached;
    }

    // Beim Kaltstart hat [authStateChanges] noch nichts geliefert. Die von
    // `Supabase.initialize` wiederhergestellte Session direkt zu lesen
    // verhindert, dass der Router kurz auf /login umleitet.
    if (!_canReachSupabase) {
      return null;
    }
    final user = _auth.currentUser;
    return user == null ? null : SupabaseUserMapper.fromSupabaseUser(user);
  }

  bool get _canReachSupabase =>
      _config.isSupabaseConfigured &&
      (_clientOverride != null || SupabaseInit.isInitialized);

  @override
  Stream<AppUser?> authStateChanges() {
    if (!_config.isSupabaseConfigured) {
      return Stream<AppUser?>.value(null);
    }
    return _auth.onAuthStateChange.asyncMap((state) async {
      final user = state.session?.user;
      if (user == null) {
        _cachedUser = null;
        return null;
      }
      final appUser = SupabaseUserMapper.fromSupabaseUser(user);
      _cachedUser = appUser;
      return appUser;
    });
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final response = await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return _requireMappedUser(response.user);
    });
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String username,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      // Supabase verschickt die Bestätigungs-E-Mail automatisch
      // ("Confirm email" im Dashboard aktiviert); der Username landet über
      // die Metadaten als display_name in public.profiles.
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'username': username.trim()},
      );
      return _requireMappedUser(response.user);
    });
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return _guard(
      () => _auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: _passwordResetRedirect,
      ),
    );
  }

  /// Ziel des Links in der Reset-Mail.
  ///
  /// Im Browser wird die Adresse aus der laufenden Instanz gebaut, damit
  /// derselbe Build unter jeder Domain funktioniert. Auf den nativen
  /// Plattformen bleibt sie null; dort greift die im Supabase-Dashboard
  /// hinterlegte Site-URL. Die erzeugte URL muss dort als Redirect-URL
  /// freigegeben sein, sonst weist Supabase sie ab.
  String? get _passwordResetRedirect {
    if (!kIsWeb) {
      return null;
    }
    return Uri.base
        .replace(path: AppRoutes.resetPassword, query: null, fragment: null)
        .toString();
  }

  @override
  Future<AppUser> updatePassword({required String newPassword}) {
    return _guard(() async {
      // Die Session stammt beim Zurücksetzen aus dem Recovery-Link, den das
      // Supabase-SDK beim Laden der Seite eingelöst hat.
      _requireSignedInUser();
      final response = await _auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return _requireMappedUser(response.user);
    });
  }

  @override
  Future<AppUser> signInWithGoogle() {
    return _guard(() async {
      final credentials = await _obtainGoogleTokens();
      final response = await _auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: credentials.idToken,
        accessToken: credentials.accessToken,
      );
      return _requireMappedUser(response.user);
    });
  }

  @override
  Future<AppUser> signInWithApple() {
    return _guard(() async {
      final credentials = await _obtainAppleTokens();
      final response = await _auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: credentials.idToken,
        nonce: credentials.rawNonce,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthUnknownFailure();
      }

      // Apple liefert den Namen nur beim allerersten Sign-In mit —
      // in die user_metadata übernehmen, falls dort noch nichts steht.
      final displayName = credentials.displayName;
      final existingUsername = user.userMetadata?['username'];
      final hasUsername =
          existingUsername is String && existingUsername.trim().isNotEmpty;
      if (displayName != null && !hasUsername) {
        final updated = await _auth.updateUser(
          UserAttributes(data: {'username': displayName}),
        );
        return _requireMappedUser(updated.user ?? user);
      }

      return _requireMappedUser(user);
    });
  }

  @override
  Future<AppUser> linkWithGoogle() {
    return _guard(() async {
      _requireSignedInUser();
      final credentials = await _obtainGoogleTokens();
      final response = await _auth.linkIdentityWithIdToken(
        provider: OAuthProvider.google,
        idToken: credentials.idToken,
        accessToken: credentials.accessToken,
      );
      return _requireMappedUser(response.user ?? _auth.currentUser);
    });
  }

  @override
  Future<AppUser> linkWithApple() {
    return _guard(() async {
      _requireSignedInUser();
      final credentials = await _obtainAppleTokens();
      final response = await _auth.linkIdentityWithIdToken(
        provider: OAuthProvider.apple,
        idToken: credentials.idToken,
        nonce: credentials.rawNonce,
      );
      return _requireMappedUser(response.user ?? _auth.currentUser);
    });
  }

  @override
  Future<void> sendEmailVerification() {
    return _guard(() async {
      final user = _requireSignedInUser();
      final email = user.email;
      if (email == null || email.isEmpty) {
        throw const AuthInvalidCredentialsFailure();
      }
      await _auth.resend(type: OtpType.signup, email: email);
    });
  }

  @override
  Future<AppUser> reloadCurrentUser() {
    return _guard(() async {
      _requireSignedInUser();
      final response = await _auth.getUser();
      return _requireMappedUser(response.user);
    });
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_signOutSupabase(), _googleSignIn.signOut()]);
    _cachedUser = null;
  }

  @override
  Future<void> deleteAccount() {
    return _guard(() async {
      _requireSignedInUser();
      // Löschung läuft über eine Edge Function, damit der Service-Role-Key
      // niemals in die App gelangt.
      await _client.functions.invoke('delete_user_account');
      await _googleSignIn.signOut();
      await _signOutSupabase();
      _cachedUser = null;
    });
  }

  /// Lokales Sign-out; Server-Fehler (z. B. bereits gelöschter Account)
  /// dürfen den Logout nicht blockieren.
  Future<void> _signOutSupabase() async {
    try {
      await _auth.signOut(scope: SignOutScope.local);
    } on AuthException {
      // Session ist serverseitig bereits ungültig — lokal trotzdem abgemeldet.
    }
  }

  User _requireSignedInUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthInvalidCredentialsFailure();
    }
    return user;
  }

  Future<({String idToken, String? accessToken})> _obtainGoogleTokens() async {
    // Ohne konfigurierte Client-ID scheitert der Flow tief im Plugin mit einer
    // unverständlichen Meldung — lieber vorher als Konfigurationsfehler melden.
    final requiredClientId = kIsWeb
        ? _config.googleWebClientId
        : _config.googleIosClientId;
    if (requiredClientId.isEmpty) {
      throw const AuthGoogleNotConfiguredFailure();
    }

    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw const AuthCancelledFailure();
    }

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw const AuthUnknownFailure();
    }
    // Im Browser liefert das Plugin nur ein ID-Token; das Access-Token käme
    // erst über einen zusätzlichen Scope-Request. Supabase verifiziert Google
    // allein über das ID-Token, das Access-Token ist optional.
    return (idToken: idToken, accessToken: googleAuth.accessToken);
  }

  Future<({String idToken, String rawNonce, String? displayName})>
  _obtainAppleTokens() async {
    final rawNonce = _auth.generateRawNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final idToken = appleCredential.identityToken;
    if (idToken == null) {
      throw const AuthUnknownFailure();
    }

    final displayName = [appleCredential.givenName, appleCredential.familyName]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');

    return (
      idToken: idToken,
      rawNonce: rawNonce,
      displayName: displayName.isEmpty ? null : displayName,
    );
  }

  Future<AppUser> _requireMappedUser(User? user) async {
    if (user == null) {
      throw const AuthUnknownFailure();
    }
    final mapped = SupabaseUserMapper.fromSupabaseUser(user);
    _cachedUser = mapped;
    await _ensureProfile(mapped);
    return mapped;
  }

  /// Absicherung für die `profiles`-Zeile: normalerweise legt der Signup-
  /// Trigger (`0005_profile_signup_trigger.sql`) sie an. Der Client-Fallback
  /// deckt Datenbanken ohne Trigger und Konten aus der Zeit davor ab.
  Future<void> _ensureProfile(AppUser user) async {
    // Ohne Session (Registrierung mit E-Mail-Bestätigung) verbietet RLS den
    // Insert — dann bleibt nur der Trigger.
    if (_auth.currentSession == null) {
      return;
    }
    try {
      await _profileRepository.ensureProfile(
        userId: user.id,
        displayName: user.username,
      );
    } catch (error) {
      // Ein fehlendes Profil darf die Anmeldung nicht blockieren; der nächste
      // Login versucht es erneut.
      debugPrint('ensureProfile fehlgeschlagen: $error');
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    if (!_config.isSupabaseConfigured) {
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
}
