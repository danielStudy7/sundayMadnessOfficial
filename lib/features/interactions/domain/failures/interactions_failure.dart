sealed class InteractionsFailure implements Exception {
  const InteractionsFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class InteractionsNetworkFailure extends InteractionsFailure {
  const InteractionsNetworkFailure() : super('network');
}

final class InteractionsNotAuthenticatedFailure extends InteractionsFailure {
  const InteractionsNotAuthenticatedFailure() : super('notAuthenticated');
}

final class InteractionsPermissionFailure extends InteractionsFailure {
  const InteractionsPermissionFailure() : super('permission');
}

final class InteractionsNotFoundFailure extends InteractionsFailure {
  const InteractionsNotFoundFailure() : super('notFound');
}

final class InteractionsUnknownFailure extends InteractionsFailure {
  const InteractionsUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
