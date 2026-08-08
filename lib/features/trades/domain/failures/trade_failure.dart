sealed class TradeFailure implements Exception {
  const TradeFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class TradeNetworkFailure extends TradeFailure {
  const TradeNetworkFailure() : super('network');
}

final class TradeNotAuthenticatedFailure extends TradeFailure {
  const TradeNotAuthenticatedFailure() : super('notAuthenticated');
}

final class TradePermissionFailure extends TradeFailure {
  const TradePermissionFailure() : super('permission');
}

final class TradeNotFoundFailure extends TradeFailure {
  const TradeNotFoundFailure() : super('notFound');
}

final class TradeValidationFailure extends TradeFailure {
  const TradeValidationFailure() : super('validation');
}

final class TradeUnknownFailure extends TradeFailure {
  const TradeUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
