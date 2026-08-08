import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';

class FeedErrorView extends StatelessWidget {
  const FeedErrorView({
    required this.onRetry,
    this.error,
    super.key,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = _detailMessage(error);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
      children: [
        Icon(
          Icons.cloud_off_outlined,
          size: 48,
          color: theme.colorScheme.error,
        ),
        const SizedBox(height: 16),
        Text(
          FeedMessages.loadError,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Center(
          child: FilledButton.tonal(
            onPressed: onRetry,
            child: const Text(FeedMessages.retry),
          ),
        ),
      ],
    );
  }

  static String? _detailMessage(Object? error) {
    if (error == null) return null;
    final text = error.toString().trim();
    if (text.isEmpty) return null;
    final cleaned = text
        .replaceFirst(RegExp(r'^(PostgrestException|Exception):\s*'), '')
        .trim();
    if (cleaned.contains('v_feed') ||
        cleaned.contains('feed_items') ||
        cleaned.contains('PGRST205')) {
      return 'Feed-Tabellen fehlen in der Datenbank. '
          'Bitte supabase/scripts/apply_feed_feature.sql '
          'im Supabase SQL-Editor ausführen.';
    }
    return cleaned;
  }
}
