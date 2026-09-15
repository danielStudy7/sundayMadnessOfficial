import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_empty_state.dart';

class PickemWeekResults extends StatelessWidget {
  const PickemWeekResults({required this.results, super.key});

  final List<PickemResultRow> results;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const PickemEmptyState(
        icon: Icons.fact_check_outlined,
        title: 'Keine bewerteten Tipps',
        body:
            'Sobald finalisierte Duelle vorliegen, siehst du hier '
            'richtig/falsch je Woche. Nicht getippte Spiele zählen mit.',
      );
    }

    final byWeek = <int, List<PickemResultRow>>{};
    for (final row in results) {
      byWeek.putIfAbsent(row.week, () => []).add(row);
    }
    final weeks = byWeek.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          PickemMessages.missedPickHint,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final week in weeks) ...[
          _WeekSection(week: week, rows: byWeek[week]!),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _WeekSection extends StatelessWidget {
  const _WeekSection({required this.week, required this.rows});

  final int week;
  final List<PickemResultRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final correctCount = rows.where((r) => r.isCorrect == true).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    PickemMessages.weekLabel(week),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  '$correctCount/${rows.length} richtig',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final row in rows) ...[
              _ResultLine(row: row),
              if (row != rows.last) const Divider(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({required this.row});

  final PickemResultRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = switch (row.isCorrect) {
      true => (Icons.check_circle, theme.colorScheme.primary),
      false => (Icons.cancel, theme.colorScheme.error),
      null => (Icons.remove_circle_outline, theme.colorScheme.outline),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${row.homeName} vs ${row.awayName}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${row.hasPick ? 'Tipp: ${row.predictedWinnerName}' : PickemMessages.noPick}'
                '${row.actualWinnerName == null ? ' · Unentschieden' : ' · Gewinner: ${row.actualWinnerName}'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
