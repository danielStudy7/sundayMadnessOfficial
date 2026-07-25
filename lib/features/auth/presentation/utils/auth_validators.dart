abstract final class PasswordValidator {
  static const minLength = 8;

  static String? validate(String? password) {
    final value = password ?? '';
    if (value.length < minLength) {
      return 'Mindestens $minLength Zeichen.';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
      return 'Mindestens ein Buchstabe erforderlich.';
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Mindestens eine Zahl erforderlich.';
    }
    return null;
  }
}

abstract final class EmailValidator {
  static final _pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? validate(String? email) {
    final value = email?.trim() ?? '';
    if (value.isEmpty) {
      return 'E-Mail ist erforderlich.';
    }
    if (!_pattern.hasMatch(value)) {
      return 'Ungültige E-Mail-Adresse.';
    }
    return null;
  }
}

abstract final class UsernameValidator {
  static const minLength = 3;
  static const maxLength = 32;

  static String? validate(String? username) {
    final value = username?.trim() ?? '';
    if (value.length < minLength) {
      return 'Mindestens $minLength Zeichen.';
    }
    if (value.length > maxLength) {
      return 'Maximal $maxLength Zeichen.';
    }
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(value)) {
      return 'Nur Buchstaben, Zahlen, Punkt, Unterstrich und Bindestrich.';
    }
    return null;
  }
}
