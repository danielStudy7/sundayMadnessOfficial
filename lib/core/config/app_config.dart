import "package:sunday_madness_official/core/config/environment.dart";

class AppConfig {
  AppConfig._({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
  });

  final Environment environment;
  final String appName;
  final String apiBaseUrl;

  static const String _environmentValue = String.fromEnvironment(
    "ENVIRONMENT",
    defaultValue: "dev",
  );

  static const String _appName = String.fromEnvironment(
    "APP_NAME",
    defaultValue: "Sunday Madness",
  );

  static const String _apiBaseUrl = String.fromEnvironment(
    "API_BASE_URL",
    defaultValue: "http://localhost:8080",
  );

  static final AppConfig instance = AppConfig._(
    environment: Environment.fromString(_environmentValue),
    appName: _appName,
    apiBaseUrl: _apiBaseUrl,
  );
}
