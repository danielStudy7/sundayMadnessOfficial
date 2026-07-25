import 'package:sunday_madness_official/core/config/environment.dart';

class AppConfig {
  AppConfig._({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.firebaseProjectId,
    required this.firebaseApiKey,
    required this.firebaseAppId,
    required this.firebaseMessagingSenderId,
    required this.firebaseAuthDomain,
    required this.firebaseIosBundleId,
    required this.googleWebClientId,
  });

  final Environment environment;
  final String appName;
  final String apiBaseUrl;

  final String firebaseProjectId;
  final String firebaseApiKey;
  final String firebaseAppId;
  final String firebaseMessagingSenderId;
  final String firebaseAuthDomain;
  final String firebaseIosBundleId;

  /// OAuth 2.0 Web client ID (Google Cloud) — required for Google Sign-In on iOS.
  final String googleWebClientId;

  bool get isFirebaseConfigured => firebaseProjectId.isNotEmpty;

  static const String _environmentValue = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static const String _appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Sunday Madness',
  );

  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const String _firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );

  static const String _firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: '',
  );

  static const String _firebaseAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '',
  );

  static const String _firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '',
  );

  static const String _firebaseAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    defaultValue: '',
  );

  static const String _firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'com.sundaymadness.sunday_madness_official',
  );

  static const String _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static final AppConfig instance = AppConfig._(
    environment: Environment.fromString(_environmentValue),
    appName: _appName,
    apiBaseUrl: _apiBaseUrl,
    firebaseProjectId: _firebaseProjectId,
    firebaseApiKey: _firebaseApiKey,
    firebaseAppId: _firebaseAppId,
    firebaseMessagingSenderId: _firebaseMessagingSenderId,
    firebaseAuthDomain: _firebaseAuthDomain,
    firebaseIosBundleId: _firebaseIosBundleId,
    googleWebClientId: _googleWebClientId,
  );
}
