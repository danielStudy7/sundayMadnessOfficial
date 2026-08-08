sealed class StatsFailure implements Exception {
  const StatsFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class StatsNetworkFailure extends StatsFailure {
  const StatsNetworkFailure() : super('network');
}

final class StatsNotAuthenticatedFailure extends StatsFailure {
  const StatsNotAuthenticatedFailure() : super('notAuthenticated');
}

final class StatsPermissionFailure extends StatsFailure {
  const StatsPermissionFailure() : super('permission');
}

final class StatsNotFoundFailure extends StatsFailure {
  const StatsNotFoundFailure() : super('notFound');
}

final class StatsUnknownFailure extends StatsFailure {
  const StatsUnknownFailure() : super('unknown');
}
