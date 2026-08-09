sealed class PickemFailure implements Exception {
  const PickemFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class PickemNetworkFailure extends PickemFailure {
  const PickemNetworkFailure() : super('network');
}

final class PickemNotAuthenticatedFailure extends PickemFailure {
  const PickemNotAuthenticatedFailure() : super('notAuthenticated');
}

final class PickemPermissionFailure extends PickemFailure {
  const PickemPermissionFailure() : super('permission');
}

/// Tipp nach Anpfiff / Finalisierung gesperrt (RLS via `matchup_is_open`).
final class PickemClosedFailure extends PickemFailure {
  const PickemClosedFailure() : super('closed');
}

final class PickemNotFoundFailure extends PickemFailure {
  const PickemNotFoundFailure() : super('notFound');
}

final class PickemValidationFailure extends PickemFailure {
  const PickemValidationFailure() : super('validation');
}

final class PickemUnknownFailure extends PickemFailure {
  const PickemUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
