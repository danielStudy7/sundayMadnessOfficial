sealed class MatchupFailure implements Exception {
  const MatchupFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class MatchupNetworkFailure extends MatchupFailure {
  const MatchupNetworkFailure() : super('network');
}

final class MatchupNotAuthenticatedFailure extends MatchupFailure {
  const MatchupNotAuthenticatedFailure() : super('notAuthenticated');
}

final class MatchupPermissionFailure extends MatchupFailure {
  const MatchupPermissionFailure() : super('permission');
}

final class MatchupNotFoundFailure extends MatchupFailure {
  const MatchupNotFoundFailure() : super('notFound');
}

final class MatchupValidationFailure extends MatchupFailure {
  const MatchupValidationFailure() : super('validation');
}

final class MatchupUnknownFailure extends MatchupFailure {
  const MatchupUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
