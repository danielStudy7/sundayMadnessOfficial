/// Katalog-Eintrag aus `achievements`.
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.code,
    required this.name,
    required this.isAuto,
    this.description,
    this.icon,
    this.category,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final String? icon;
  final String? category;
  final bool isAuto;
}
