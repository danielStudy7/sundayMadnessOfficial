import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/presentation/utils/stats_messages.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

/// Luck Index: horizontale Balken (positiv grün / negativ rot).
class LuckIndexChart extends StatelessWidget {
  const LuckIndexChart({required this.rows, super.key});

  final List<LuckIndexRow> rows;

  static const _positiveGreen = Color(0xFF2E7D32);
  static const _negativeRed = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const StatsEmptyState(
        icon: Icons.casino_outlined,
        title: 'Luck Index fehlt',
        body:
            'Der Luck Index braucht Matchup-Daten (Wochen-Ergebnisse). '
            'Sobald Matchups erfasst sind, erscheint hier die All-Play-Bilanz.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxAbs = rows
        .map((r) => r.luck.abs())
        .fold<double>(0.05, (prev, v) => v > prev ? v : prev);
    final chartHeight = (rows.length * 36.0).clamp(180.0, 520.0);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'Luck Index',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Reale Win-% minus erwartete Win-% (All-Play). '
          'Grün = glücklich, Rot = unglücklich.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: chartHeight,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxAbs * 1.15,
              minY: -maxAbs * 1.15,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final row = rows[group.x.toInt()];
                    return BarTooltipItem(
                      '${row.displayName}\n${StatsMessages.formatLuck(row.luck)}',
                      TextStyle(
                        color: scheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) {
                      if (value != meta.min &&
                          value != 0 &&
                          value != meta.max) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        value.toStringAsFixed(2),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 56,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= rows.length) {
                        return const SizedBox.shrink();
                      }
                      final name = rows[index].displayName;
                      final short = name.length > 8
                          ? '${name.substring(0, 7)}…'
                          : name;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Transform.rotate(
                          angle: -0.6,
                          child: Text(
                            short,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxAbs / 2,
                getDrawingHorizontalLine: (value) {
                  final isZero = value.abs() < 0.0001;
                  return FlLine(
                    color: isZero
                        ? scheme.onSurface.withValues(alpha: 0.35)
                        : scheme.outlineVariant.withValues(alpha: 0.5),
                    strokeWidth: isZero ? 1.5 : 1,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              barGroups: [
                for (var i = 0; i < rows.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: rows[i].luck,
                        width: rows.length > 10 ? 10 : 14,
                        borderRadius: BorderRadius.circular(3),
                        color: rows[i].luck >= 0
                            ? _positiveGreen
                            : _negativeRed,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _LuckListTile(row: rows[i], rank: i + 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LuckListTile extends StatelessWidget {
  const _LuckListTile({required this.row, required this.rank});

  final LuckIndexRow row;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final luckColor = row.luck >= 0
        ? LuckIndexChart._positiveGreen
        : LuckIndexChart._negativeRed;

    return ListTile(
      dense: true,
      leading: Text(
        '$rank',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      title: Text(
        row.displayName,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        [
          if (row.actualWinPct != null)
            'Ist ${StatsMessages.formatPct(row.actualWinPct!)}',
          if (row.expectedWinPct != null)
            'Soll ${StatsMessages.formatPct(row.expectedWinPct!)}',
        ].join(' · '),
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        StatsMessages.formatLuck(row.luck),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: luckColor,
        ),
      ),
    );
  }
}
