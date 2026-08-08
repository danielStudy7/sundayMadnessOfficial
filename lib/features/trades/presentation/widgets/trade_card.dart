import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_detail.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_side.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';

/// Karte: beide Trade-Seiten aus `v_trade_evaluation` + optionaler Sieger.
class TradeCard extends StatelessWidget {
  const TradeCard({
    required this.trade,
    this.onOpenTribunal,
    this.onEditPoints,
    this.onDelete,
    super.key,
  });

  final SeasonTrade trade;
  final VoidCallback? onOpenTribunal;
  final VoidCallback? onEditPoints;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final winner = trade.winner;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenTribunal,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _headline(trade),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (winner != null)
                    Chip(
                      avatar: Icon(
                        Icons.emoji_events,
                        size: 16,
                        color: AppTheme.trophyAmber,
                      ),
                      label: Text('Sieger: ${winner.displayName}'),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  if (onOpenTribunal != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: TradeMessages.openTribunal,
                      onPressed: onOpenTribunal,
                      icon: const Icon(Icons.gavel_outlined),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                  if (onEditPoints != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Punkte bearbeiten',
                      onPressed: onEditPoints,
                      icon: const Icon(Icons.edit_outlined),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Trade löschen',
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: scheme.error,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              if (trade.note != null && trade.note!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  trade.note!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (trade.sides.isEmpty)
                Text(
                  'Noch keine Bewertung (Punkte nach Trade fehlen).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide =
                        constraints.maxWidth >= AppBreakpoints.compact * 0.85;
                    final sideCards = [
                      for (final side in trade.sides)
                        _SideColumn(
                          side: side,
                          items: _itemsTo(trade.items, side.managerId),
                        ),
                    ];
                    if (wide && sideCards.length >= 2) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < sideCards.length; i++) ...[
                            if (i > 0) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.swap_horiz,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(child: sideCards[i]),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < sideCards.length; i++) ...[
                          if (i > 0) ...[
                            const SizedBox(height: 8),
                            Icon(
                              Icons.swap_vert,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                          ],
                          sideCards[i],
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  static List<TradeItemDetail> _itemsTo(
    List<TradeItemDetail> items,
    String managerId,
  ) {
    return [
      for (final item in items)
        if (item.toManagerId == managerId) item,
    ];
  }

  static String _headline(SeasonTrade trade) {
    final parts = <String>[];
    if (trade.week != null) {
      parts.add('Woche ${trade.week}');
    }
    if (trade.executedAt != null) {
      final d = trade.executedAt!;
      parts.add(
        '${d.day.toString().padLeft(2, '0')}.'
        '${d.month.toString().padLeft(2, '0')}.'
        '${d.year}',
      );
    }
    if (parts.isEmpty) {
      return 'Trade';
    }
    return parts.join(' · ');
  }
}

class _SideColumn extends StatelessWidget {
  const _SideColumn({required this.side, required this.items});

  final TradeSide side;
  final List<TradeItemDetail> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: side.isWinner
            ? AppTheme.trophyAmber.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: side.isWinner
            ? Border.all(color: AppTheme.trophyAmber.withValues(alpha: 0.5))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    side.displayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (side.isWinner)
                  Icon(
                    Icons.emoji_events,
                    size: 18,
                    color: AppTheme.trophyAmber,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${side.playersReceived} Spieler · '
              '${TradeMessages.formatPts(side.pointsReceived)} Pkt',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${item.playerName}'
                    '${item.pointsAfter == null ? '' : ' (${TradeMessages.formatPts(item.pointsAfter)})'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
