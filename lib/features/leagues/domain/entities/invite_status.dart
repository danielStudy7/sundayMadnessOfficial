/// Spiegelt das Postgres-Enum `invite_status` aus 0001_schema.sql.
enum InviteStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  expired('expired');

  const InviteStatus(this.value);

  /// Wert, wie ihn Postgres erwartet.
  final String value;

  static InviteStatus fromValue(String? value) {
    return InviteStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => InviteStatus.pending,
    );
  }
}
