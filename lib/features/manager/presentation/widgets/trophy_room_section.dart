import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/trophy_room.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_empty_state.dart';

/// Trophy Room: Championships, Runner-ups, Toilet Bowls, Regular-Season-Titel.
class TrophyRoomSection extends StatelessWidget {
  const TrophyRoomSection({required this.trophyRoom, super.key});

  final TrophyRoom trophyRoom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trophy Room',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Titel und „Ehren“ über alle Saisons',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (!trophyRoom.hasAny)
          const ManagerEmptyState(
            icon: Icons.emoji_events_outlined,
            title: 'Noch keine Trophäen',
            body:
                'Sobald Saisons abgeschlossen und Ränge gesetzt sind, '
                'erscheinen hier die Titel.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 420;
              final tiles = [
                _TrophyTile(
                  icon: Icons.emoji_events,
                  label: 'Championships',
                  count: trophyRoom.championships,
                  color: AppTheme.trophyAmber,
                ),
                _TrophyTile(
                  icon: Icons.military_tech_outlined,
                  label: 'Runner-ups',
                  count: trophyRoom.runnerUps,
                  color: scheme.onSurfaceVariant,
                ),
                _TrophyTile(
                  icon: Icons.water_drop_outlined,
                  label: 'Toilet Bowls',
                  count: trophyRoom.toiletBowls,
                  color: AppTheme.penaltyRed,
                ),
                _TrophyTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Regular Season',
                  count: trophyRoom.regularSeasonTitles,
                  color: scheme.primary,
                ),
              ];

              if (wide) {
                return SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < tiles.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(child: tiles[i]),
                      ],
                    ],
                  ),
                );
              }

              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.45,
                children: tiles,
              );
            },
          ),
      ],
    );
  }
}

class _TrophyTile extends StatelessWidget {
  const _TrophyTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = count > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: active ? color : scheme.onSurfaceVariant,
              size: 26,
            ),
            const Spacer(),
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: active ? color : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
