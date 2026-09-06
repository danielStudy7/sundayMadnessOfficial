import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_all_time_stats.dart';
import 'package:sunday_madness_official/features/manager/presentation/utils/manager_messages.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_empty_state.dart';

/// Regular-Season-All-Time-Kennzahlen aus `v_all_time_stats`
/// (nur abgeschlossene Saisons).
class AllTimeStatsSection extends StatelessWidget {
  const AllTimeStatsSection({required this.stats, super.key});

  final ManagerAllTimeStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Regular Season All-Time Statistik',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Regular-Season-Kennzahlen über abgeschlossene Saisons',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (!stats.hasData)
          const ManagerEmptyState(
            icon: Icons.bar_chart_outlined,
            title: 'Noch keine Stats',
            body:
                'Sobald mindestens eine Saison abgeschlossen ist, '
                'erscheinen hier Siegquote, PPG und mehr.',
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  _StatRow(
                    label: 'Saisons',
                    value: '${stats.seasons}',
                  ),
                  _StatRow(
                    label: 'Bilanz',
                    value: ManagerMessages.recordLine(
                      wins: stats.wins,
                      losses: stats.losses,
                      ties: stats.ties,
                    ),
                  ),
                  _StatRow(
                    label: 'Win-%',
                    value: ManagerMessages.formatPct(stats.winPct),
                  ),
                  _StatRow(
                    label: 'Punkte (PF / PA)',
                    value:
                        '${ManagerMessages.formatPts(stats.totalPf)} / '
                        '${ManagerMessages.formatPts(stats.totalPa)}',
                  ),
                  _StatRow(
                    label: 'PPG / PAPG',
                    value:
                        '${ManagerMessages.formatPpg(stats.ppg)} / '
                        '${ManagerMessages.formatPpg(stats.papg)}',
                  ),
                  _StatRow(
                    label: 'Playoff-Auftritte',
                    value: '${stats.playoffAppearances}',
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, color: scheme.outlineVariant),
      ],
    );
  }
}
