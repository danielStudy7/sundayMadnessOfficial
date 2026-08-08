sealed class DashboardFailure implements Exception {
  const DashboardFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class DashboardNetworkFailure extends DashboardFailure {
  const DashboardNetworkFailure() : super('network');
}

final class DashboardNotAuthenticatedFailure extends DashboardFailure {
  const DashboardNotAuthenticatedFailure() : super('notAuthenticated');
}

final class DashboardPermissionFailure extends DashboardFailure {
  const DashboardPermissionFailure() : super('permission');
}

final class DashboardNotFoundFailure extends DashboardFailure {
  const DashboardNotFoundFailure() : super('notFound');
}

final class DashboardUnknownFailure extends DashboardFailure {
  const DashboardUnknownFailure() : super('unknown');
}
