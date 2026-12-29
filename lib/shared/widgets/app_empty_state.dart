import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/design/app_spacing.dart';
import 'package:sunday_madness_official/shared/widgets/route_line.dart';
import 'package:sunday_madness_official/shared/widgets/score_tiles.dart';

/// Leerzustand mit RouteLine, Titel, Text und optionalen Aktionen.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.body,
    this.actions = const [],
    this.useScoreTiles = false,
    super.key,
  });

  final String title;
  final String body;
  final List<Widget> actions;
  final bool useScoreTiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadii.surface),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (useScoreTiles)
                    const ScoreTiles(value: '  ', size: ScoreTileSize.small)
                  else
                    const RouteLine(),
                  const SizedBox(height: AppSpacing.md),
                  Text(title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(spacing: 8, runSpacing: 8, children: actions),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
