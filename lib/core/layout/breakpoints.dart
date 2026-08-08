/// Responsive Breakpoints für Web/Desktop-Layouts.
abstract final class AppBreakpoints {
  /// Handy / schmale Fenster.
  static const double compact = 600;

  /// Tablet / schmale Desktop-Fenster — zweispaltig möglich.
  static const double medium = 900;

  /// Breite Desktop-Fenster.
  static const double expanded = 1200;

  static bool isMediumOrUp(double width) => width >= medium;

  static bool isExpanded(double width) => width >= expanded;
}
