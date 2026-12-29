import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/shared/widgets/hub_page_layout.dart';
import 'package:sunday_madness_official/shared/widgets/score_tiles.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({required this.uri, super.key});

  final String uri;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HubPageLayout(
      maxWidth: 520,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ScoreTiles(value: '404', size: ScoreTileSize.hero),
            const SizedBox(height: 20),
            Text('Seite nicht gefunden', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              uri,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go(AppRoutes.leagues),
              child: const Text('Zu meinen Ligen'),
            ),
          ],
        ),
      ),
    );
  }
}
