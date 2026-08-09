import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/utils/head_to_head_messages.dart';

/// Vergleichs-Card: Manager je einmal, Bilanz darunter, dann Ø Punkte.
class HeadToHeadComparisonCard extends StatelessWidget {
  const HeadToHeadComparisonCard({required this.record, super.key});

  final HeadToHeadRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final managerLeads = record.wins > record.opponentWins;
    final opponentLeads = record.opponentWins > record.wins;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${record.games} '
              '${record.games == 1 ? 'Spiel' : 'Spiele'}'
              '${record.ties > 0 ? ' · ${record.ties} Unentschieden' : ''}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ManagerColumn(
                    name: record.managerName,
                    wins: record.wins,
                    losses: record.losses,
                    avgPoints: record.avgPf,
                    highlighted: managerLeads,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Text(
                    'vs',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: _ManagerColumn(
                    name: record.opponentName,
                    wins: record.opponentWins,
                    losses: record.opponentLosses,
                    avgPoints: record.avgPa,
                    highlighted: opponentLeads,
                  ),
                ),
              ],
            ),
            if (record.hasBiggestWin) ...[
              const SizedBox(height: 20),
              Divider(height: 1, color: scheme.outlineVariant),
              const SizedBox(height: 16),
              Text(
                'Größter Sieg: ${HeadToHeadMessages.formatBiggestWin(
                  winnerName: record.biggestWinWinnerName,
                  margin: record.biggestWinMargin,
                )}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ManagerColumn extends StatelessWidget {
  const _ManagerColumn({
    required this.name,
    required this.wins,
    required this.losses,
    required this.avgPoints,
    required this.highlighted,
  });

  final String name;
  final int wins;
  final int losses;
  final double? avgPoints;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primaryContainer.withValues(alpha: 0.55)
            : null,
        borderRadius: BorderRadius.circular(12),
        border: highlighted
            ? Border.all(color: scheme.primary, width: 1.5)
            : Border.all(color: Colors.transparent, width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$wins ${wins == 1 ? 'Sieg' : 'Siege'}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$losses ${losses == 1 ? 'Niederlage' : 'Niederlagen'}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'Ø Punkte',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            HeadToHeadMessages.formatAvg(avgPoints),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
