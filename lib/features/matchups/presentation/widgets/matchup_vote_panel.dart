import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';

class MatchupVotePanel extends StatelessWidget {
  const MatchupVotePanel({
    required this.homeManagerId,
    required this.awayManagerId,
    required this.homeName,
    required this.awayName,
    required this.summary,
    required this.isOpen,
    required this.isSaving,
    required this.onPick,
    super.key,
  });

  final String homeManagerId;
  final String awayManagerId;
  final String homeName;
  final String awayName;
  final MatchupPickSummary summary;
  final bool isOpen;
  final bool isSaving;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = summary.totalPicks;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              MatchupMessages.predictionsTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              MatchupMessages.predictionsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (isOpen) ...[
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: isSaving
                          ? null
                          : () => onPick(homeManagerId),
                      child: Text(
                        summary.myPredictedWinnerId == homeManagerId
                            ? '✓ $homeName'
                            : homeName,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: isSaving
                          ? null
                          : () => onPick(awayManagerId),
                      child: Text(
                        summary.myPredictedWinnerId == awayManagerId
                            ? '✓ $awayName'
                            : awayName,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  summary.hasPicked
                      ? 'Dein Tipp: '
                          '${summary.myPredictedWinnerId == homeManagerId ? homeName : awayName}'
                      : 'Keine Prognose abgegeben.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            if (total == 0)
              Text(
                'Noch keine Tipps.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              _PickBar(
                label: homeName,
                count: summary.homePickCount,
                share: summary.homeShare,
              ),
              const SizedBox(height: 8),
              _PickBar(
                label: awayName,
                count: summary.awayPickCount,
                share: summary.awayShare,
              ),
              const SizedBox(height: 8),
              Text(
                '$total ${total == 1 ? 'Tipp' : 'Tipps'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PickBar extends StatelessWidget {
  const _PickBar({
    required this.label,
    required this.count,
    required this.share,
  });

  final String label;
  final int count;
  final double share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(
              '$count (${(share * 100).round()} %)',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: share,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
