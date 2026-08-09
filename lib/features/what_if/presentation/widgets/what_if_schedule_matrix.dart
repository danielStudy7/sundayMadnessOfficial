import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/presentation/providers/what_if_providers.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';

/// Sortierbare Matrix aller Alternativ-Spielpläne; eigene Zeile hervorgehoben.
class WhatIfScheduleMatrix extends StatelessWidget {
  const WhatIfScheduleMatrix({
    required this.rows,
    required this.sortMode,
    required this.onSortChanged,
    super.key,
  });

  final List<WhatIfScheduleRow> rows;
  final WhatIfSortMode sortMode;
  final ValueChanged<WhatIfSortMode> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sorted = _sorted(rows, sortMode);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    WhatIfMessages.matrixTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<WhatIfSortMode>(
                  tooltip: 'Sortierung',
                  initialValue: sortMode,
                  onSelected: onSortChanged,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: WhatIfSortMode.winsDesc,
                      child: Text(WhatIfMessages.sortByWins),
                    ),
                    PopupMenuItem(
                      value: WhatIfSortMode.winPctDesc,
                      child: Text(WhatIfMessages.sortByWinPct),
                    ),
                    PopupMenuItem(
                      value: WhatIfSortMode.nameAsc,
                      child: Text(WhatIfMessages.sortByName),
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sort,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _sortLabel(sortMode),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var i = 0; i < sorted.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            _MatrixTile(row: sorted[i]),
          ],
        ],
      ),
    );
  }

  static String _sortLabel(WhatIfSortMode mode) {
    return switch (mode) {
      WhatIfSortMode.winsDesc => WhatIfMessages.sortByWins,
      WhatIfSortMode.winPctDesc => WhatIfMessages.sortByWinPct,
      WhatIfSortMode.nameAsc => WhatIfMessages.sortByName,
    };
  }

  static List<WhatIfScheduleRow> _sorted(
    List<WhatIfScheduleRow> rows,
    WhatIfSortMode mode,
  ) {
    final copy = [...rows];
    switch (mode) {
      case WhatIfSortMode.winsDesc:
        copy.sort((a, b) {
          final byWins = b.wins.compareTo(a.wins);
          if (byWins != 0) {
            return byWins;
          }
          return a.scheduleOfName
              .toLowerCase()
              .compareTo(b.scheduleOfName.toLowerCase());
        });
      case WhatIfSortMode.winPctDesc:
        copy.sort((a, b) {
          final ap = a.winPct ?? -1;
          final bp = b.winPct ?? -1;
          final byPct = bp.compareTo(ap);
          if (byPct != 0) {
            return byPct;
          }
          return b.wins.compareTo(a.wins);
        });
      case WhatIfSortMode.nameAsc:
        copy.sort(
          (a, b) => a.scheduleOfName
              .toLowerCase()
              .compareTo(b.scheduleOfName.toLowerCase()),
        );
    }
    return copy;
  }
}

class _MatrixTile extends StatelessWidget {
  const _MatrixTile({required this.row});

  final WhatIfScheduleRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isOwn = row.isActual;

    return Material(
      color: isOwn
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : Colors.transparent,
      child: ListTile(
        dense: true,
        title: Text(
          isOwn
              ? WhatIfMessages.ownScheduleLabel
              : WhatIfMessages.scheduleLine(row.scheduleOfName, row.recordLabel),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isOwn ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        subtitle: isOwn
            ? Text(
                '${row.scheduleOfName}: ${row.recordLabel}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            : Text(
                WhatIfMessages.winPctLabel(row.winPct),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
        trailing: Text(
          row.recordLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: isOwn ? scheme.primary : null,
          ),
        ),
      ),
    );
  }
}
