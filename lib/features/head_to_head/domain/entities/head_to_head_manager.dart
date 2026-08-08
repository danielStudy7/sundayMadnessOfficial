/// Manager-Option für die H2H-Dropdowns (Liga-scoped).
class HeadToHeadManager {
  const HeadToHeadManager({
    required this.id,
    required this.displayName,
  });

  final String id;
  final String displayName;

  String get initial {
    final name = displayName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }
}
