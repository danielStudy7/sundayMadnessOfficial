import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';
import 'package:sunday_madness_official/features/achievements/presentation/utils/achievement_messages.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_empty_state.dart';

/// Badge-Grid aus `manager_achievements` + `achievements`.
class BadgeGridSection extends StatelessWidget {
  const BadgeGridSection({
    required this.badges,
    this.onAward,
    super.key,
  });

  final List<ManagerBadge> badges;
  final VoidCallback? onAward;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Achievements',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (onAward != null)
              TextButton.icon(
                onPressed: onAward,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Verleihen'),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Badges aus dem Achievement-Katalog',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (badges.isEmpty)
          const ManagerEmptyState(
            icon: Icons.military_tech_outlined,
            title: 'Noch keine Badges',
            body:
                'Sobald Achievements verliehen oder automatisch vergeben '
                'werden, erscheinen sie hier.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 520
                  ? 3
                  : constraints.maxWidth >= 360
                      ? 2
                      : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemBuilder: (context, index) =>
                    _BadgeTile(badge: badges[index]),
              );
            },
          ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final ManagerBadge badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final achievement = badge.achievement;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _iconFor(achievement.code),
                  color: AppTheme.trophyAmber,
                  size: 26,
                ),
                const Spacer(),
                Text(
                  AchievementMessages.categoryLabel(achievement.category),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              achievement.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              _subtitle(badge),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  static String _subtitle(ManagerBadge badge) {
    if (badge.seasonYear != null) {
      return 'Saison ${badge.seasonYear}';
    }
    if (badge.achievement.description != null &&
        badge.achievement.description!.isNotEmpty) {
      return badge.achievement.description!;
    }
    return badge.achievement.code;
  }

  static IconData _iconFor(String code) {
    return switch (code) {
      'champion' => Icons.emoji_events,
      'perfect_regular' => Icons.star_outline,
      'sacko' => Icons.sentiment_very_dissatisfied_outlined,
      'highest_week' => Icons.local_fire_department_outlined,
      'comeback_king' => Icons.trending_up,
      'goat' => Icons.military_tech,
      'lucky_devil' => Icons.casino_outlined,
      'bridesmaid' => Icons.workspace_premium_outlined,
      _ => Icons.military_tech_outlined,
    };
  }
}
