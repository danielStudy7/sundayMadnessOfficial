sealed class WhatIfFailure implements Exception {
  const WhatIfFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class WhatIfNetworkFailure extends WhatIfFailure {
  const WhatIfNetworkFailure() : super('network');
}

final class WhatIfNotAuthenticatedFailure extends WhatIfFailure {
  const WhatIfNotAuthenticatedFailure() : super('notAuthenticated');
}

final class WhatIfPermissionFailure extends WhatIfFailure {
  const WhatIfPermissionFailure() : super('permission');
}

final class WhatIfNotFoundFailure extends WhatIfFailure {
  const WhatIfNotFoundFailure() : super('notFound');
}

final class WhatIfUnknownFailure extends WhatIfFailure {
  const WhatIfUnknownFailure([this.detail]) : super('unknown');

  /// Optionaler technischer Hinweis für die UI (PostgREST-Message).
  final String? detail;
}
