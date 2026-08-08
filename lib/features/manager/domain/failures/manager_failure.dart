sealed class ManagerFailure implements Exception {
  const ManagerFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class ManagerNetworkFailure extends ManagerFailure {
  const ManagerNetworkFailure() : super('network');
}

final class ManagerNotAuthenticatedFailure extends ManagerFailure {
  const ManagerNotAuthenticatedFailure() : super('notAuthenticated');
}

final class ManagerPermissionFailure extends ManagerFailure {
  const ManagerPermissionFailure() : super('permission');
}

final class ManagerNotFoundFailure extends ManagerFailure {
  const ManagerNotFoundFailure() : super('notFound');
}

final class ManagerInvalidAvatarFailure extends ManagerFailure {
  const ManagerInvalidAvatarFailure() : super('invalidAvatar');
}

final class ManagerUnknownFailure extends ManagerFailure {
  const ManagerUnknownFailure() : super('unknown');
}
