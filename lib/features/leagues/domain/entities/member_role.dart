/// Spiegelt das Postgres-Enum `member_role` aus 0001_schema.sql.
enum MemberRole {
  owner('owner'),
  admin('admin'),
  member('member');

  const MemberRole(this.value);

  /// Wert, wie ihn Postgres erwartet.
  final String value;

  /// owner und admin dürfen laut `is_league_admin` (0002_rls.sql) schreiben.
  bool get canManageLeague => this == MemberRole.owner || this == MemberRole.admin;

  static MemberRole fromValue(String? value) {
    return MemberRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => MemberRole.member,
    );
  }
}
