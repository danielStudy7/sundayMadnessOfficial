import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/presentation/utils/stats_messages.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

/// GOAT-Leaderboard mit aufklappbarer Score-Aufschlüsselung.
class GoatLeaderboard extends StatelessWidget {
  const GoatLeaderboard({required this.rows, super.key});

  final List<GoatRankingRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const StatsEmptyState(
        icon: Icons.military_tech_outlined,
        title: 'Noch kein GOAT-Ranking',
        body:
            'Das Ranking zählt erst abgeschlossene Saisons. Sobald '
            'mindestens eine Saison abgeschlossen ist, erscheint hier das '
            'All-Time-Leaderboard mit gewichtetem Score.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'GOAT-Ranking',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Nur abgeschlossene Saisons · Titel ×40 + Playoffs ×5 + '
          'Win-% ×60 + PPG-Delta ×2',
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
                _GoatTile(row: rows[i], rank: i + 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GoatTile extends StatelessWidget {
  const _GoatTile({required this.row, required this.rank});

  final GoatRankingRow row;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLeader = rank == 1;
    final winPctPart = row.winPctContribution;

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      leading: SizedBox(
        width: 28,
        child: Text(
          '$rank',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: isLeader ? scheme.secondary : scheme.onSurface,
          ),
        ),
      ),
      title: Text(
        row.displayName,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${row.championships} Titel · ${row.playoffAppearances} Playoffs',
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        StatsMessages.formatScore(row.goatScore),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: isLeader ? scheme.secondary : scheme.onSurface,
        ),
      ),
      children: [
        _BreakdownRow(
          label: 'Titel (${row.championships} × 40)',
          value: StatsMessages.formatScore(row.titlesContribution),
        ),
        _BreakdownRow(
          label: 'Playoffs (${row.playoffAppearances} × 5)',
          value: StatsMessages.formatScore(row.playoffsContribution),
        ),
        _BreakdownRow(
          label: winPctPart == null
              ? 'Win-%'
              : 'Win-% (${StatsMessages.formatPct(row.winPct!)} × 60)',
          value: winPctPart == null
              ? '—'
              : StatsMessages.formatScore(winPctPart),
        ),
        _BreakdownRow(
          label: 'PPG',
          value: row.ppg == null ? '—' : StatsMessages.formatPpg(row.ppg!),
        ),
        const SizedBox(height: 4),
        _BreakdownRow(
          label: 'GOAT-Score',
          value: StatsMessages.formatScore(row.goatScore),
          emphasize: true,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.push(AppRoutes.manager(row.managerId)),
            icon: const Icon(Icons.person_outline, size: 18),
            label: const Text('Profil öffnen'),
          ),
        ),
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasize
        ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
