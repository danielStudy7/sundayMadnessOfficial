import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/utils/dashboard_messages.dart';

/// Aktuelle Saison-Tabelle: Rang, Name, Record, Points For.
class StandingsTable extends StatelessWidget {
  const StandingsTable({required this.standings, super.key});

  final List<StandingRow> standings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _HeaderCell('#', flex: 1, theme: theme),
                _HeaderCell('Manager', flex: 5, theme: theme),
                _HeaderCell('Record', flex: 3, theme: theme, alignEnd: true),
                _HeaderCell('PF', flex: 2, theme: theme, alignEnd: true),
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          for (var i = 0; i < standings.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            _StandingTile(row: standings[i], index: i),
          ],
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(
    this.label, {
    required this.flex,
    required this.theme,
    this.alignEnd = false,
  });

  final String label;
  final int flex;
  final ThemeData theme;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _StandingTile extends StatelessWidget {
  const _StandingTile({required this.row, required this.index});

  final StandingRow row;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rank = row.displayRank ?? (index + 1);
    final isLeader = rank == 1;

    return InkWell(
      onTap: () => context.push(AppRoutes.manager(row.managerId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$rank',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isLeader ? scheme.secondary : scheme.onSurface,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      row.displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (row.madePlayoffs) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 14,
                      color: scheme.secondary.withValues(alpha: 0.85),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                row.record,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                DashboardMessages.formatPoints(row.pointsFor),
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
