import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_vote_option.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';

/// Balken je Option aus `v_trade_vote_breakdown` — nur nach eigener Stimme.
class TribunalResultsBars extends StatelessWidget {
  const TribunalResultsBars({
    required this.options,
    required this.totalVotes,
    super.key,
  });

  final List<TradeVoteOption> options;
  final int totalVotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                TradeMessages.resultsTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$totalVotes Stimme${totalVotes == 1 ? '' : 'n'}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (options.isEmpty)
          Text(
            'Noch keine weiteren Stimmen.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          for (final option in options) ...[
            _ResultBar(option: option),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({required this.option});

  final TradeVoteOption option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = (option.pct / 100).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: option.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (option.isMyVote)
                      TextSpan(
                        text: ' · ${TradeMessages.yourVote}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Text(
              '${option.pct.toStringAsFixed(option.pct == option.pct.roundToDouble() ? 0 : 1)}% · ${option.votes}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            backgroundColor: scheme.surfaceContainerHighest,
            color: option.isMyVote ? scheme.primary : scheme.secondary,
          ),
        ),
      ],
    );
  }
}
