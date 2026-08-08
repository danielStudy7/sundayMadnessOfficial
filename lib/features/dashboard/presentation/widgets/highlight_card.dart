import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/utils/dashboard_messages.dart';

/// Kompakte Highlight-Karte — füllt die verfügbare Höhe in einer Reihe.
class HighlightCard extends StatelessWidget {
  const HighlightCard({
    required this.title,
    required this.icon,
    required this.highlight,
    this.emptyLabel = 'Noch offen',
    super.key,
  });

  final String title;
  final IconData icon;
  final DashboardHighlight? highlight;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasData = highlight != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: scheme.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              hasData ? highlight!.displayName : emptyLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: hasData ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              hasData &&
                      highlight!.value != null &&
                      highlight!.valueLabel != null
                  ? '${DashboardMessages.formatValue(highlight!.value!)} '
                      '${highlight!.valueLabel}'
                  : ' ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gleich breite und hohe Highlight-Karten in einer Reihe.
class HighlightCardsRow extends StatelessWidget {
  const HighlightCardsRow({required this.cards, super.key});

  final List<HighlightCard> cards;

  static const double _cardHeight = 132;
  static const double _cardWidth = 200;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRow = constraints.maxWidth >= AppBreakpoints.compact * 0.8;

        if (useRow) {
          return SizedBox(
            height: _cardHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: cards[i]),
                ],
              ],
            ),
          );
        }

        return SizedBox(
          height: _cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return SizedBox(
                width: _cardWidth,
                height: _cardHeight,
                child: cards[index],
              );
            },
          ),
        );
      },
    );
  }
}
