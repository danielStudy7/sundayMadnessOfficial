sealed class HeadToHeadFailure implements Exception {
  const HeadToHeadFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class HeadToHeadNetworkFailure extends HeadToHeadFailure {
  const HeadToHeadNetworkFailure() : super('network');
}

final class HeadToHeadNotAuthenticatedFailure extends HeadToHeadFailure {
  const HeadToHeadNotAuthenticatedFailure() : super('notAuthenticated');
}

final class HeadToHeadPermissionFailure extends HeadToHeadFailure {
  const HeadToHeadPermissionFailure() : super('permission');
}

final class HeadToHeadNotFoundFailure extends HeadToHeadFailure {
  const HeadToHeadNotFoundFailure() : super('notFound');
}

final class HeadToHeadUnknownFailure extends HeadToHeadFailure {
  const HeadToHeadUnknownFailure() : super('unknown');
}
