/// Responsive Breakpoints laut Design-Grundlagen.
abstract final class AppBreakpoints {
  /// Handy / schmale Fenster — NavigationBar unten, 20 px Rand.
  static const double compact = 600;

  /// Ab Tablet: NavigationRail. Entspricht [compact].
  static const double medium = 600;

  /// Breite Desktop-Fenster — Seitenleiste, zwei Spalten.
  static const double expanded = 1200;

  /// Maximale Inhaltsbreite in der Liga.
  static const double leagueContentMax = 1160;

  /// Maximale Inhaltsbreite auf Hub-Seiten (Start, Ligen).
  static const double hubContentMax = 1120;

  /// Dialoge ab Tablet.
  static const double dialogMax = 480;

  static bool isCompact(double width) => width < compact;

  static bool isMediumOrUp(double width) => width >= medium;

  static bool isExpanded(double width) => width >= expanded;

  static double pagePadding(double width) => isCompact(width) ? 20 : 32;
}
