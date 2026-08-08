sealed class LeagueFailure implements Exception {
  const LeagueFailure(this.messageKey);

  /// Key mapped to user-safe German copy in presentation layer.
  final String messageKey;
}

final class LeagueConfigurationFailure extends LeagueFailure {
  const LeagueConfigurationFailure() : super('configuration');
}

final class LeagueNetworkFailure extends LeagueFailure {
  const LeagueNetworkFailure() : super('network');
}

final class LeagueNotAuthenticatedFailure extends LeagueFailure {
  const LeagueNotAuthenticatedFailure() : super('notAuthenticated');
}

/// RLS hat die Abfrage abgelehnt (fehlende owner/admin-Rolle).
final class LeaguePermissionFailure extends LeagueFailure {
  const LeaguePermissionFailure() : super('permission');
}

final class LeagueNotFoundFailure extends LeagueFailure {
  const LeagueNotFoundFailure() : super('leagueNotFound');
}

final class LeagueNameRequiredFailure extends LeagueFailure {
  const LeagueNameRequiredFailure() : super('nameRequired');
}

/// Die letzte owner-Zeile einer Liga darf nicht entfernt werden
/// (Trigger `t_league_members_last_owner`).
final class LeagueLastOwnerFailure extends LeagueFailure {
  const LeagueLastOwnerFailure() : super('lastOwner');
}

final class InvitationNotFoundFailure extends LeagueFailure {
  const InvitationNotFoundFailure() : super('invitationNotFound');
}

final class InvitationExpiredFailure extends LeagueFailure {
  const InvitationExpiredFailure() : super('invitationExpired');
}

final class InvitationAlreadyUsedFailure extends LeagueFailure {
  const InvitationAlreadyUsedFailure() : super('invitationAlreadyUsed');
}

final class InvitationDeclinedFailure extends LeagueFailure {
  const InvitationDeclinedFailure() : super('invitationDeclined');
}

final class LeagueUnknownFailure extends LeagueFailure {
  const LeagueUnknownFailure() : super('unknown');
}
