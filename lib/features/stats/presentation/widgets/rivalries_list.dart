import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

/// Rivalitäten aus `v_rivalries` mit aufgelösten Manager-Namen.
class RivalriesList extends StatelessWidget {
  const RivalriesList({required this.rows, super.key});

  final List<RivalryPair> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const StatsEmptyState(
        icon: Icons.sports_kabaddi_outlined,
        title: 'Noch keine Rivalitäten',
        body:
            'Rivalitäten brauchen Matchup-Daten — bereits das erste '
            'gemeinsame Spiel zwischen zwei Managern zählt.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'Rivalitäten',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Paare ab dem ersten gemeinsamen Spiel, sortiert nach '
          'Häufigkeit und Ausgeglichenheit',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _RivalryTile(pair: rows[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RivalryTile extends StatelessWidget {
  const _RivalryTile({required this.pair});

  final RivalryPair pair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final balanceLabel = pair.balance == 0
        ? 'ausgeglichen'
        : 'Differenz ${pair.balance}';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text.rich(
        TextSpan(
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          children: [
            TextSpan(text: pair.managerAName),
            TextSpan(
              text: '  vs  ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: scheme.onSurfaceVariant,
              ),
            ),
            TextSpan(text: pair.managerBName),
          ],
        ),
      ),
      subtitle: Text(
        '${pair.totalGames} Spiele · $balanceLabel',
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.local_fire_department_outlined,
        color: scheme.secondary.withValues(alpha: 0.85),
      ),
    );
  }
}
