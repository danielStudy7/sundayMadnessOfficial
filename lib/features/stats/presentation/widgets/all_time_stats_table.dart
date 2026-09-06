import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/presentation/utils/stats_messages.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

/// Karriere-Werte aller Manager über alle Saisons, alphabetisch sortiert.
class AllTimeStatsTable extends StatelessWidget {
  const AllTimeStatsTable({required this.rows, super.key});

  final List<AllTimeStatsRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const StatsEmptyState(
        icon: Icons.table_chart_outlined,
        title: 'Noch keine Regular-Season-All-Time-Werte',
        body:
            'Regular Season All-Time zählt erst abgeschlossene Saisons. '
            'Sobald mindestens eine Saison abgeschlossen ist, erscheinen '
            'hier PPG, PPG against, Bilanz und Siegquote aller Manager.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'Regular Season All-Time Statistik',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Nur abgeschlossene Saisons — alphabetisch, ohne Ranking.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const _HeaderRow(),
              Divider(height: 1, color: scheme.outlineVariant),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _AllTimeTile(row: rows[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'PPG = Punkte pro Spiel, PAPG = Gegenpunkte pro Spiel. '
          'Tippe auf einen Manager für das Profil.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

const _managerFlex = 7;
const _valueFlex = 3;

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            flex: _managerFlex,
            child: Text('Manager', style: style),
          ),
          Expanded(
            flex: _valueFlex,
            child: Text('Bilanz', textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: _valueFlex,
            child: Text('Win-%', textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: _valueFlex,
            child: Text('PPG', textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: _valueFlex,
            child: Text('PAPG', textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

class _AllTimeTile extends StatelessWidget {
  const _AllTimeTile({required this.row});

  final AllTimeStatsRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final valueStyle = theme.textTheme.bodyMedium;
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final diff = row.pointsDiffPerGame;

    return InkWell(
      onTap: () => context.push(AppRoutes.manager(row.managerId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: _managerFlex,
                  child: Text(
                    row.displayName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _valueFlex,
                  child: Text(
                    row.record,
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
                Expanded(
                  flex: _valueFlex,
                  child: Text(
                    StatsMessages.formatOptionalPct(row.winPct),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
                Expanded(
                  flex: _valueFlex,
                  child: Text(
                    StatsMessages.formatOptionalPpg(row.ppg),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
                Expanded(
                  flex: _valueFlex,
                  child: Text(
                    StatsMessages.formatOptionalPpg(row.papg),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                '${row.seasons} Saisons',
                '${row.games} Spiele',
                '${row.playoffAppearances} Playoffs',
                if (diff != null) 'Diff ${StatsMessages.formatDiff(diff)}',
                'PF ${StatsMessages.formatPoints(row.totalPf)}',
                'PA ${StatsMessages.formatPoints(row.totalPa)}',
              ].join(' · '),
              style: mutedStyle,
            ),
          ],
        ),
      ),
    );
  }
}
