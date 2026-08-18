sealed class SeasonFailure implements Exception {
  const SeasonFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class SeasonNetworkFailure extends SeasonFailure {
  const SeasonNetworkFailure() : super('network');
}

final class SeasonNotAuthenticatedFailure extends SeasonFailure {
  const SeasonNotAuthenticatedFailure() : super('notAuthenticated');
}

final class SeasonPermissionFailure extends SeasonFailure {
  const SeasonPermissionFailure() : super('permission');
}

final class SeasonNotFoundFailure extends SeasonFailure {
  const SeasonNotFoundFailure() : super('notFound');
}

final class SeasonDuplicateYearFailure extends SeasonFailure {
  const SeasonDuplicateYearFailure() : super('duplicateYear');
}

final class SeasonDuplicateManagerFailure extends SeasonFailure {
  const SeasonDuplicateManagerFailure() : super('duplicateManager');
}

final class SeasonParticipantInUseFailure extends SeasonFailure {
  const SeasonParticipantInUseFailure() : super('participantInUse');
}

final class SeasonValidationFailure extends SeasonFailure {
  const SeasonValidationFailure() : super('validation');
}

final class SeasonUnknownFailure extends SeasonFailure {
  const SeasonUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
