abstract final class SeasonYearValidator {
  static const minYear = 2000;
  static const maxYear = 2100;

  static String? validate(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null) {
      return 'Jahr ist erforderlich.';
    }
    if (parsed < minYear || parsed > maxYear) {
      return 'Jahr muss zwischen $minYear und $maxYear liegen.';
    }
    return null;
  }

  static int? parse(String? value) => int.tryParse(value?.trim() ?? '');

  static bool isCompleteByDefault(int year, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return year < current.year;
  }
}

abstract final class SeasonGamesValidator {
  static const minGames = 1;
  static const maxGames = 30;

  static String? validate(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null) {
      return 'Anzahl Spiele ist erforderlich.';
    }
    if (parsed < minGames || parsed > maxGames) {
      return 'Zwischen $minGames und $maxGames Spielen.';
    }
    return null;
  }

  static int? parse(String? value) => int.tryParse(value?.trim() ?? '');
}

abstract final class SeasonManagerNameValidator {
  static const minLength = 2;
  static const maxLength = 40;

  static String? validate(String? value) {
    final name = value?.trim() ?? '';
    if (name.length < minLength) {
      return 'Mindestens $minLength Zeichen.';
    }
    if (name.length > maxLength) {
      return 'Maximal $maxLength Zeichen.';
    }
    return null;
  }
}

abstract final class SeasonNonNegativeIntValidator {
  static String? validate(String? value, {required String label}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null) {
      return '$label ist erforderlich.';
    }
    if (parsed < 0) {
      return '$label darf nicht negativ sein.';
    }
    return null;
  }

  static int? parse(String? value) => int.tryParse(value?.trim() ?? '');
}

abstract final class SeasonNonNegativeDoubleValidator {
  static String? validate(String? value, {required String label}) {
    final parsed = double.tryParse(value?.trim().replaceAll(',', '.') ?? '');
    if (parsed == null) {
      return '$label ist erforderlich.';
    }
    if (parsed < 0) {
      return '$label darf nicht negativ sein.';
    }
    return null;
  }

  static double? parse(String? value) =>
      double.tryParse(value?.trim().replaceAll(',', '.') ?? '');
}
