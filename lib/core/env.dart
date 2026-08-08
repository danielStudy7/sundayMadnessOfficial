/// Konfiguration aus `--dart-define` bzw. `--dart-define-from-file`.
///
/// Werte werden über `String.fromEnvironment` zur Compile-Zeit eingebettet;
/// siehe `config/env/*.json` und die Targets im `Makefile`.
library;

enum Environment {
  dev,
  staging,
  prod;

  static Environment fromString(String value) {
    return Environment.values.firstWhere(
      (environment) => environment.name == value,
      orElse: () => Environment.dev,
    );
  }

  bool get isProduction => this == Environment.prod;
}

class Env {
  Env._({
    required this.environment,
    required this.appName,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleWebClientId,
    required this.googleIosClientId,
  });

  /// Nur für Tests: erlaubt das Injizieren abweichender Werte.
  const Env.test({
    this.environment = Environment.dev,
    this.appName = 'Sunday Madness',
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.googleWebClientId = '',
    this.googleIosClientId = '',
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
      _isFilledIn(supabaseUrl) && _isFilledIn(supabaseAnonKey);

  /// Unersetzte Werte aus `config/env/example.json` — sonst startet die App
  /// scheinbar konfiguriert und scheitert erst später an einem toten Host.
  static const _templateValues = {
    'https://your-project-ref.supabase.co',
    'your-anon-key',
  };

  static bool _isFilledIn(String value) =>
      value.isNotEmpty && !_templateValues.contains(value);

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

  static final Env instance = Env._(
    environment: Environment.fromString(_environmentValue),
    appName: _appName,
    supabaseUrl: _supabaseUrl,
    supabaseAnonKey: _supabaseAnonKey,
    googleWebClientId: _googleWebClientId,
    googleIosClientId: _googleIosClientId,
  );
}
