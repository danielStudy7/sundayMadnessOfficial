import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';

/// Karte mit echter Bilanz, Best/Worst/Ø und Narrativ-Satz.
class WhatIfSummaryCard extends StatelessWidget {
  const WhatIfSummaryCard({required this.summary, super.key});

  final WhatIfSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final avg = summary.avgWinsAllSchedules;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              WhatIfMessages.summaryTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              WhatIfMessages.regularSeasonOnly,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatChip(
                  label: WhatIfMessages.actualLabel,
                  value: WhatIfMessages.record(
                    summary.actualWins,
                    summary.actualLosses,
                    summary.actualTies,
                  ),
                  emphasized: true,
                ),
                _StatChip(
                  label: WhatIfMessages.avgLabel,
                  value: avg == null
                      ? '–'
                      : avg.toStringAsFixed(avg == avg.roundToDouble() ? 0 : 1),
                ),
                _StatChip(
                  label: WhatIfMessages.bestCaseLabel,
                  value: '${summary.bestCaseWins} W',
                ),
                _StatChip(
                  label: WhatIfMessages.worstCaseLabel,
                  value: '${summary.worstCaseWins} W',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              WhatIfMessages.narrative(summary),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: emphasized
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: emphasized
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: emphasized ? scheme.onPrimaryContainer : null,
            ),
          ),
        ],
      ),
    );
  }
}
