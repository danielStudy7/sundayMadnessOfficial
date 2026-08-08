sealed class AchievementFailure implements Exception {
  const AchievementFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class AchievementNetworkFailure extends AchievementFailure {
  const AchievementNetworkFailure() : super('network');
}

final class AchievementNotAuthenticatedFailure extends AchievementFailure {
  const AchievementNotAuthenticatedFailure() : super('notAuthenticated');
}

final class AchievementPermissionFailure extends AchievementFailure {
  const AchievementPermissionFailure() : super('permission');
}

final class AchievementNotFoundFailure extends AchievementFailure {
  const AchievementNotFoundFailure() : super('notFound');
}

final class AchievementValidationFailure extends AchievementFailure {
  const AchievementValidationFailure() : super('validation');
}

final class AchievementUnknownFailure extends AchievementFailure {
  const AchievementUnknownFailure() : super('unknown');
}
