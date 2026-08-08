/// Spiegelt das Postgres-Enum `league_platform` aus 0001_schema.sql.
enum LeaguePlatform {
  nflFantasy('nfl_fantasy'),
  sleeper('sleeper'),
  espn('espn'),
  yahoo('yahoo'),
  other('other');

  const LeaguePlatform(this.value);

  /// Wert, wie ihn Postgres erwartet.
  final String value;

  static LeaguePlatform fromValue(String? value) {
    return LeaguePlatform.values.firstWhere(
      (platform) => platform.value == value,
      orElse: () => LeaguePlatform.other,
    );
  }
}
