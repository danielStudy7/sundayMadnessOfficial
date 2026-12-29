import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';

/// Seitenkopf ohne Material-AppBar: Titel, optionale Aktionen.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    required this.title,
    this.actions = const [],
    this.leading,
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(child: Text(title, style: AppTypography.pageTitle(context))),
          ...actions,
        ],
      ),
    );
  }
}

/// Quadratischer Tonal-Icon-Button, 44 × 44.
class AppTonalIconButton extends StatelessWidget {
  const AppTonalIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        maximumSize: const Size(44, 44),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}
