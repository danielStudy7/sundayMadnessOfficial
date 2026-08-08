import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/utils/head_to_head_messages.dart';

/// Vergleichs-Card: Bilanz, Win-Share-Balken, avg PF/PA, größter Sieg.
class HeadToHeadComparisonCard extends StatelessWidget {
  const HeadToHeadComparisonCard({required this.record, super.key});

  final HeadToHeadRecord record;

  static const _winColor = Color(0xFF2E7D32);
  static const _lossColor = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recordLine = HeadToHeadMessages.recordLine(
      wins: record.wins,
      losses: record.losses,
      ties: record.ties,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${record.managerName}  vs  ${record.opponentName}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${record.games} '
              '${record.games == 1 ? 'Spiel' : 'Spiele'}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              recordLine,
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Siege – Niederlagen'
              '${record.ties > 0 ? ' – Unentschieden' : ''}',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _WinLossBar(
              wins: record.wins,
              losses: record.losses,
              winColor: _winColor,
              lossColor: _lossColor,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${record.wins} S',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: _winColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${record.losses} N',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: _lossColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _MetricRow(
              label: 'Ø Punkte (PF)',
              left: HeadToHeadMessages.formatAvg(record.avgPf),
              right: HeadToHeadMessages.formatAvg(record.avgPa),
              leftCaption: record.managerName,
              rightCaption: record.opponentName,
            ),
            const SizedBox(height: 16),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 22,
                  color: scheme.secondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Größter Sieg',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        HeadToHeadMessages.formatMargin(
                          record.biggestWinMargin,
                        ),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WinLossBar extends StatelessWidget {
  const _WinLossBar({
    required this.wins,
    required this.losses,
    required this.winColor,
    required this.lossColor,
  });

  final int wins;
  final int losses;
  final Color winColor;
  final Color lossColor;

  @override
  Widget build(BuildContext context) {
    final decided = wins + losses;
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            if (decided == 0) ...[
              Expanded(
                child: ColoredBox(color: scheme.surfaceContainerHighest),
              ),
            ] else ...[
              if (wins > 0)
                Expanded(
                  flex: wins,
                  child: ColoredBox(color: winColor),
                ),
              if (losses > 0)
                Expanded(
                  flex: losses,
                  child: ColoredBox(color: lossColor),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.left,
    required this.right,
    required this.leftCaption,
    required this.rightCaption,
  });

  final String label;
  final String left;
  final String right;
  final String leftCaption;
  final String rightCaption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    left,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    leftCaption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'vs',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    right,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rightCaption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
