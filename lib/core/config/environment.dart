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
