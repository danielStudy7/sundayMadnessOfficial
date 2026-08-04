import 'package:sunday_madness_official/core/config/environment.dart';

class AppConfig {
  AppConfig._({
    required this.environment,
    required this.appName,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleWebClientId,
    required this.googleIosClientId,
  });

  final Environment environment;
  final String appName;

  /// Supabase-Projekt-URL, z. B. `https://your-project-ref.supabase.co`
  final String supabaseUrl;

  /// Öffentlicher Publishable/Anon-Key des Supabase-Projekts.
  final String supabaseAnonKey;

  /// OAuth 2.0 Web client ID (Google Cloud) — als serverClientId für Google
  /// Sign-In benötigt, damit Supabase das ID-Token verifizieren kann.
  final String googleWebClientId;

  /// OAuth 2.0 iOS client ID (Google Cloud) — für Google Sign-In auf iOS.
  final String googleIosClientId;

  bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String _environmentValue = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static const String _appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Sunday Madness',
  );

  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static const String _googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '',
  );

  static final AppConfig instance = AppConfig._(
    environment: Environment.fromString(_environmentValue),
    appName: _appName,
    supabaseUrl: _supabaseUrl,
    supabaseAnonKey: _supabaseAnonKey,
    googleWebClientId: _googleWebClientId,
    googleIosClientId: _googleIosClientId,
  );
}
