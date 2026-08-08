abstract final class LeagueNameValidator {
  static const minLength = 3;
  static const maxLength = 60;

  static String? validate(String? name) {
    final value = name?.trim() ?? '';
    if (value.isEmpty) {
      return 'Liga-Name ist erforderlich.';
    }
    if (value.length < minLength) {
      return 'Mindestens $minLength Zeichen.';
    }
    if (value.length > maxLength) {
      return 'Maximal $maxLength Zeichen.';
    }
    return null;
  }
}

abstract final class InvitationTokenValidator {
  /// `invitations.token` ist `encode(gen_random_bytes(16), 'hex')`
  /// — also 32 Hex-Zeichen (siehe 0001_schema.sql).
  static final _pattern = RegExp(r'^[0-9a-fA-F]{32}$');

  static String? validate(String? token) {
    final value = token?.trim() ?? '';
    if (value.isEmpty) {
      return 'Einladungscode ist erforderlich.';
    }
    if (!_pattern.hasMatch(value)) {
      return 'Der Code besteht aus 32 Zeichen (a–f und Ziffern).';
    }
    return null;
  }
}
