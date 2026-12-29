import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_error_state.dart';

class FeedErrorView extends StatelessWidget {
  const FeedErrorView({required this.onRetry, this.error, super.key});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final detail = _detailMessage(error);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        AppErrorState(
          title: FeedMessages.loadError,
          body:
              detail ??
              'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.',
          onRetry: onRetry,
          retryLabel: FeedMessages.retry,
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
