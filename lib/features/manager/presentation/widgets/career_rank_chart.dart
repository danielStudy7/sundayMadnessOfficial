import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/career_rank_point.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_empty_state.dart';

/// Rangverlauf: `final_rank` je Jahr, Y-Achse invertiert (Platz 1 oben).
class CareerRankChart extends StatelessWidget {
  const CareerRankChart({required this.points, super.key});

  final List<CareerRankPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Karriere-Verlauf',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Finaler Saisonrang je Jahr (Platz 1 oben)',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (points.isEmpty)
          const ManagerEmptyState(
            icon: Icons.show_chart,
            title: 'Noch kein Rangverlauf',
            body:
                'Sobald Saisons mit finalem Rang vorliegen, erscheint hier '
                'der Verlauf über die Jahre.',
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
              child: SizedBox(
                height: 220,
                child: _RankLineChart(points: points),
              ),
            ),
          ),
      ],
    );
  }
}

class _RankLineChart extends StatelessWidget {
  const _RankLineChart({required this.points});

  final List<CareerRankPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final years = points.map((p) => p.year).toList(growable: false);
    final ranks = points.map((p) => p.finalRank).toList(growable: false);
    final minYear = years.reduce((a, b) => a < b ? a : b);
    final maxYear = years.reduce((a, b) => a > b ? a : b);
    final worstRank = ranks.reduce((a, b) => a > b ? a : b);

    // Negierte Ränge: Platz 1 liegt oben (größeres Y).
    final spots = [
      for (final p in points)
        FlSpot(p.year.toDouble(), -p.finalRank.toDouble()),
    ];

    final minX = minYear.toDouble();
    final maxX = maxYear == minYear ? minYear + 1.0 : maxYear.toDouble();
    final minY = -worstRank.toDouble() - 0.5;
    const maxY = -0.5;

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return [
                for (final spot in touchedSpots)
                  LineTooltipItem(
                    '${spot.x.toInt()}: Platz ${(-spot.y).round()}',
                    TextStyle(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
              ];
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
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
                final rankExact = -value;
                final rank = rankExact.round();
                if ((rankExact - rank).abs() > 0.01) {
                  return const SizedBox.shrink();
                }
                if (rank < 1 || rank > worstRank) {
                  return const SizedBox.shrink();
                }
                return Text(
                  '$rank',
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
              reservedSize: 28,
              interval: _yearInterval(minYear, maxYear),
              getTitlesWidget: (value, meta) {
                final year = value.round();
                if (year < minYear || year > maxYear) {
                  return const SizedBox.shrink();
                }
                if ((value - year).abs() > 0.01) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '$year',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: points.length > 2,
            curveSmoothness: 0.2,
            color: scheme.secondary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: scheme.secondary,
                  strokeWidth: 2,
                  strokeColor: scheme.surface,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: scheme.secondary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  static double _yearInterval(int minYear, int maxYear) {
    final span = maxYear - minYear;
    if (span <= 4) {
      return 1;
    }
    if (span <= 8) {
      return 2;
    }
    return 3;
  }
}
