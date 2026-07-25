/// Extensible roles for authorization checks (server claims / admin tooling later).
enum AppRole {
  user,
  moderator,
  admin;

  static AppRole? tryParse(String value) {
    final normalized = value.trim().toLowerCase();
    for (final role in AppRole.values) {
      if (role.name == normalized) {
        return role;
      }
    }
    return null;
  }
}
