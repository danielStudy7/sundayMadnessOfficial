import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';

/// Balken je Alternativ-Spielplan; horizontale Linie = echte Siege.
class WhatIfScheduleChart extends StatelessWidget {
  const WhatIfScheduleChart({
    required this.rows,
    required this.actualWins,
    super.key,
  });

  final List<WhatIfScheduleRow> rows;
  final int actualWins;

  @override
  Widget build(BuildContext context) {
    final alternatives = [
      for (final row in rows)
        if (!row.isActual) row,
    ];
    if (alternatives.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxWins = alternatives
        .map((r) => r.wins)
        .fold<int>(actualWins, (prev, v) => v > prev ? v : prev);
    final chartHeight = (alternatives.length * 40.0).clamp(160.0, 420.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              WhatIfMessages.chartTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Linie = ${WhatIfMessages.actualLabel} ($actualWins Siege)',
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
                  maxY: (maxWins + 1).toDouble(),
                  minY: 0,
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: actualWins.toDouble(),
                        color: scheme.error,
                        strokeWidth: 2,
                        dashArray: const [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                          labelResolver: (_) => '$actualWins',
                        ),
                      ),
                    ],
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final row = alternatives[group.x.toInt()];
                        return BarTooltipItem(
                          '${row.scheduleOfName}\n${row.recordLabel}',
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
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value != value.roundToDouble()) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            '${value.toInt()}',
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
                        reservedSize: 52,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= alternatives.length) {
                            return const SizedBox.shrink();
                          }
                          final name = alternatives[index].scheduleOfName;
                          final short = name.length > 8
                              ? '${name.substring(0, 7)}…'
                              : name;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Transform.rotate(
                              angle: -0.55,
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
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    for (var i = 0; i < alternatives.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: alternatives[i].wins.toDouble(),
                            width: alternatives.length > 10 ? 10 : 14,
                            borderRadius: BorderRadius.circular(3),
                            color: alternatives[i].wins >= actualWins
                                ? scheme.primary
                                : scheme.tertiary,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
