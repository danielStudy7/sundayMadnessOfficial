import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/toilet_bowl_row.dart';
import 'package:sunday_madness_official/features/stats/presentation/utils/stats_messages.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

/// Toilet-Bowl / Last-Place-Historie.
class ToiletBowlList extends StatelessWidget {
  const ToiletBowlList({required this.rows, super.key});

  final List<ToiletBowlRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const StatsEmptyState(
        icon: Icons.sentiment_very_dissatisfied_outlined,
        title: 'Keine Toilet-Bowl-Daten',
        body:
            'Sobald Saison-Ergebnisse mit Finalplatzierungen vorliegen, '
            'erscheint hier die Last-Place-Historie.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'Toilet Bowl',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Letzte Plätze, beste Platzierung und durchschnittlicher Finish',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    _HeaderCell('Manager', flex: 5, theme: theme),
                    _HeaderCell('Last', flex: 2, theme: theme, alignEnd: true),
                    _HeaderCell('Best', flex: 2, theme: theme, alignEnd: true),
                    _HeaderCell('Ø', flex: 2, theme: theme, alignEnd: true),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _ToiletBowlTile(row: rows[i], index: i),
              ],
            ],
          ),
        ),
      ],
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

class _ToiletBowlTile extends StatelessWidget {
  const _ToiletBowlTile({required this.row, required this.index});

  final ToiletBowlRow row;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isWorst = index == 0 && row.lastPlaces > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              row.displayName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isWorst ? scheme.error : null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${row.lastPlaces}',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              row.bestFinish?.toString() ?? '—',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              row.avgFinish == null
                  ? '—'
                  : StatsMessages.formatScore(row.avgFinish!),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
