import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/data/models/feed_entry.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/relative_time.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_reactions_bar.dart';

/// Typspezifische Feed-Card (result, trade, champion, …).
class FeedItemCard extends StatelessWidget {
  const FeedItemCard({
    required this.entry,
    required this.myEmojis,
    required this.onToggleReaction,
    required this.onOpenComments,
    required this.onVoteTrade,
    super.key,
  });

  final FeedEntry entry;
  final Set<String> myEmojis;
  final ValueChanged<String> onToggleReaction;
  final VoidCallback onOpenComments;
  final VoidCallback onVoteTrade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _CardStyle.forType(entry.type, theme);

    return Card(
      color: style.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: style.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(entry: entry, accent: style.accent),
            const SizedBox(height: 12),
            Text(
              entry.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: style.titleColor,
              ),
            ),
            const SizedBox(height: 8),
            _TypeBody(
              entry: entry,
              onVoteTrade: onVoteTrade,
            ),
            const SizedBox(height: 8),
            FeedReactionsBar(
              entry: entry,
              myEmojis: myEmojis,
              onToggle: onToggleReaction,
              onOpenComments: onOpenComments,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.entry, required this.accent});

  final FeedEntry entry;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = FeedMessages.actorName(entry);
    final created = entry.created_at;

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: (accent ?? theme.colorScheme.surfaceContainerHighest)
              .withValues(alpha: 0.35),
          foregroundImage: entry.actor_avatar == null
              ? null
              : NetworkImage(entry.actor_avatar!),
          child: Text(
            FeedMessages.actorInitial(entry),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (created != null)
                Text(
                  relativeTime(created),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        _TypeBadge(type: entry.type),
      ],
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, icon) = switch (type) {
      'result' => ('Ergebnis', Icons.sports_score_outlined),
      'trade' => ('Trade', Icons.gavel_outlined),
      'champion' => ('Champion', Icons.emoji_events),
      'sacko' => ('Sacko', Icons.sentiment_very_dissatisfied_outlined),
      'fact' => ('Fakt', Icons.format_quote),
      'achievement' => ('Badge', Icons.military_tech_outlined),
      'record' => ('Rekord', Icons.timeline),
      'post' => ('Post', Icons.edit_outlined),
      _ => (type, Icons.article_outlined),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeBody extends StatelessWidget {
  const _TypeBody({
    required this.entry,
    required this.onVoteTrade,
  });

  final FeedEntry entry;
  final VoidCallback onVoteTrade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return switch (entry.type) {
      'result' => _ResultBody(entry: entry),
      'trade' => _TradeBody(entry: entry, onVote: onVoteTrade),
      'champion' => _TextBody(
          entry: entry,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppTheme.trophyAmber,
            fontWeight: FontWeight.w600,
          ),
        ),
      'sacko' => _TextBody(
          entry: entry,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontStyle: FontStyle.italic,
            color: theme.colorScheme.error.withValues(alpha: 0.95),
          ),
        ),
      'fact' => _FactBody(entry: entry),
      'achievement' => _AchievementBody(entry: entry),
      _ => _TextBody(
          entry: entry,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
    };
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.entry});

  final FeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = entry.body?.trim();
    final meta = entry.meta;
    final week = meta?['week'];
    final margin = meta?['margin'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (score != null && score.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              score,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        if (week != null || margin != null) ...[
          const SizedBox(height: 8),
          Text(
            [
              if (week != null) 'Woche $week',
              if (margin != null) 'Vorsprung: $margin',
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _TradeBody extends StatelessWidget {
  const _TradeBody({required this.entry, required this.onVote});

  final FeedEntry entry;
  final VoidCallback onVote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = entry.body?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (body != null && body.isNotEmpty)
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: onVote,
          icon: const Icon(Icons.how_to_vote_outlined),
          label: const Text(FeedMessages.voteNow),
        ),
      ],
    );
  }
}

class _FactBody extends StatelessWidget {
  const _FactBody({required this.entry});

  final FeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quote = entry.body?.trim();
    if (quote == null || quote.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.7),
            width: 3,
          ),
        ),
      ),
      child: Text(
        '„$quote“',
        style: theme.textTheme.bodyLarge?.copyWith(
          fontStyle: FontStyle.italic,
          height: 1.35,
        ),
      ),
    );
  }
}

class _AchievementBody extends StatelessWidget {
  const _AchievementBody({required this.entry});

  final FeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = entry.body?.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.trophyAmber.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.military_tech,
            color: AppTheme.trophyAmber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: body == null || body.isEmpty
              ? const SizedBox.shrink()
              : Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
        ),
      ],
    );
  }
}

class _TextBody extends StatelessWidget {
  const _TextBody({required this.entry, this.style});

  final FeedEntry entry;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final body = entry.body?.trim();
    if (body == null || body.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(body, style: style);
  }
}

class _CardStyle {
  const _CardStyle({
    required this.background,
    required this.border,
    this.accent,
    this.titleColor,
  });

  final Color background;
  final Color border;
  final Color? accent;
  final Color? titleColor;

  factory _CardStyle.forType(String type, ThemeData theme) {
    final scheme = theme.colorScheme;
    return switch (type) {
      'champion' => _CardStyle(
          background: AppTheme.trophyAmber.withValues(alpha: 0.12),
          border: AppTheme.trophyAmber.withValues(alpha: 0.55),
          accent: AppTheme.trophyAmber,
          titleColor: AppTheme.trophyAmber,
        ),
      'sacko' => _CardStyle(
          background: scheme.error.withValues(alpha: 0.10),
          border: scheme.error.withValues(alpha: 0.45),
          accent: scheme.error,
          titleColor: scheme.error,
        ),
      'trade' => _CardStyle(
          background: scheme.primary.withValues(alpha: 0.08),
          border: scheme.primary.withValues(alpha: 0.35),
          accent: scheme.primary,
        ),
      'fact' => _CardStyle(
          background: scheme.surfaceContainerLow,
          border: scheme.outlineVariant,
          accent: scheme.primary,
        ),
      'result' => _CardStyle(
          background: scheme.surfaceContainerLow,
          border: scheme.outlineVariant,
          accent: AppTheme.turfGreen,
        ),
      _ => _CardStyle(
          background: scheme.surfaceContainerLow,
          border: scheme.outlineVariant,
        ),
    };
  }
}
