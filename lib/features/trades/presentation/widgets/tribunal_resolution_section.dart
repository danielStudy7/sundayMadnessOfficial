import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_evaluation_side.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';

/// Eingeklappte Auflösung mit realen Punkten — klar vom Voting getrennt.
class TribunalResolutionSection extends StatelessWidget {
  const TribunalResolutionSection({
    required this.unlocked,
    required this.sides,
    super.key,
  });

  final bool unlocked;
  final List<TradeEvaluationSide> sides;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          enabled: unlocked,
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          leading: Icon(
            Icons.lock_open_outlined,
            color: unlocked
                ? scheme.onSurfaceVariant
                : scheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          title: Text(
            TradeMessages.resolutionTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: unlocked
                  ? null
                  : scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
          subtitle: Text(
            unlocked
                ? TradeMessages.resolutionHint
                : TradeMessages.resolutionLocked,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          children: [
            if (sides.isEmpty)
              Text(
                'Noch keine Punkte nach dem Trade hinterlegt.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              for (var i = 0; i < sides.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _EvaluationRow(side: sides[i], sides: sides),
              ],
          ],
        ),
      ),
    );
  }
}

class _EvaluationRow extends StatelessWidget {
  const _EvaluationRow({required this.side, required this.sides});

  final TradeEvaluationSide side;
  final List<TradeEvaluationSide> sides;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isTop = _isTopPoints(side, sides);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isTop
            ? AppTheme.trophyAmber.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: isTop
            ? Border.all(color: AppTheme.trophyAmber.withValues(alpha: 0.45))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    side.displayName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${side.playersReceived} Spieler',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${TradeMessages.formatPts(side.pointsReceived)} Pkt',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isTop ? AppTheme.trophyAmber : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _isTopPoints(
    TradeEvaluationSide side,
    List<TradeEvaluationSide> sides,
  ) {
    final pts = side.pointsReceived;
    if (pts == null) return false;
    var max = pts;
    var ties = 0;
    for (final other in sides) {
      final p = other.pointsReceived;
      if (p == null) continue;
      if (p > max) max = p;
    }
    for (final other in sides) {
      if (other.pointsReceived == max) ties++;
    }
    return pts == max && ties == 1;
  }
}
