sealed class ImportFailure implements Exception {
  const ImportFailure(this.messageKey, {this.detail});

  final String messageKey;

  /// Optionale technische Detailmeldung (z. B. PostgREST-Text).
  final String? detail;
}

final class ImportPermissionFailure extends ImportFailure {
  const ImportPermissionFailure({super.detail}) : super('permission');
}

final class ImportCancelledFailure extends ImportFailure {
  const ImportCancelledFailure() : super('cancelled');
}

final class ImportInvalidFileFailure extends ImportFailure {
  const ImportInvalidFileFailure({super.detail}) : super('invalidFile');
}

final class ImportNetworkFailure extends ImportFailure {
  const ImportNetworkFailure({super.detail}) : super('network');
}

final class ImportMissingExternalIdFailure extends ImportFailure {
  const ImportMissingExternalIdFailure({super.detail})
      : super('missingExternalId');
}

final class ImportSleeperFailure extends ImportFailure {
  const ImportSleeperFailure({super.detail}) : super('sleeper');
}

final class ImportSleeperNotDeployedFailure extends ImportFailure {
  const ImportSleeperNotDeployedFailure({super.detail})
      : super('sleeperNotDeployed');
}

final class ImportUnknownFailure extends ImportFailure {
  const ImportUnknownFailure({super.detail}) : super('unknown');
}
