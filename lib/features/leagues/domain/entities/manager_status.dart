/// Spiegelt das Postgres-Enum `manager_status` aus 0007_manager_status.sql.
enum ManagerStatus {
  active('active'),
  ausgetreten('ausgetreten');

  const ManagerStatus(this.value);

  /// Wert, wie ihn Postgres erwartet.
  final String value;

  bool get isActive => this == ManagerStatus.active;

  static ManagerStatus fromValue(String? value) {
    return ManagerStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => ManagerStatus.active,
    );
  }
}
