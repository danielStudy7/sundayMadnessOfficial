import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_side.dart';

/// Zwei blinde Trade-Seiten: nur Spieler, keine Punkte/Bewertung.
class TribunalBlindSides extends StatelessWidget {
  const TribunalBlindSides({required this.sides, super.key});

  final List<BlindTradeSide> sides;

  @override
  Widget build(BuildContext context) {
    if (sides.isEmpty) {
      return Text(
        'Keine getauschten Spieler gefunden.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppBreakpoints.compact * 0.85;
        final cards = [
          for (final side in sides) _BlindSideCard(side: side),
        ];

        if (wide && cards.length >= 2) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.swap_horiz,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(child: cards[i]),
              ],
            ],
          );
        }

        return Column(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 8),
                Icon(
                  Icons.swap_vert,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
              ],
              cards[i],
            ],
          ],
        );
      },
    );
  }
}

class _BlindSideCard extends StatelessWidget {
  const _BlindSideCard({required this.side});

  final BlindTradeSide side;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              side.displayName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${side.playersReceived} Spieler erhalten',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (side.players.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final player in side.players)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    _playerLine(player.name, player.position, player.nflTeam),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String _playerLine(String name, String? position, String? nflTeam) {
    final meta = [
      if (position != null && position.isNotEmpty) position,
      if (nflTeam != null && nflTeam.isNotEmpty) nflTeam,
    ].join(' · ');
    if (meta.isEmpty) return '• $name';
    return '• $name ($meta)';
  }
}

