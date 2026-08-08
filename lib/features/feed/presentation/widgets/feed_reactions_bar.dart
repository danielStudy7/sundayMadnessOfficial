import 'package:flutter/material.dart';
import 'package:sunday_madness_official/data/models/feed_entry.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';

/// Emoji-Reaktionen: Tippen togglet die eigene Reaktion.
class FeedReactionsBar extends StatelessWidget {
  const FeedReactionsBar({
    required this.entry,
    required this.myEmojis,
    required this.onToggle,
    required this.onOpenComments,
    super.key,
  });

  final FeedEntry entry;
  final Set<String> myEmojis;
  final ValueChanged<String> onToggle;
  final VoidCallback onOpenComments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final emoji in FeedMessages.reactionEmojis)
                _ReactionChip(
                  emoji: emoji,
                  count: FeedMessages.reactionCount(entry, emoji),
                  selected: myEmojis.contains(emoji),
                  onTap: () => onToggle(emoji),
                ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onOpenComments,
          icon: Icon(
            Icons.chat_bubble_outline,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          label: Text(
            '${entry.comment_count}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({
    required this.emoji,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.18)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              if (count > 0) ...[
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
