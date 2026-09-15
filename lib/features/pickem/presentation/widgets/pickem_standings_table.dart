import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_empty_state.dart';

class PickemStandingsTable extends StatelessWidget {
  const PickemStandingsTable({required this.standings, super.key});

  final List<PickemStanding> standings;

  @override
  Widget build(BuildContext context) {
    if (standings.isEmpty) {
      return const PickemEmptyState(
        icon: Icons.leaderboard_outlined,
        title: 'Noch keine Auswertung',
        body:
            'Sobald Duelle finalisiert sind, erscheint hier die Pick\'em-Tabelle. '
            'Gewertet werden alle Spiele — nicht nur abgegebene Tipps.',
      );
    }

    final theme = Theme.of(context);
    final oracle = standings.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: theme.colorScheme.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        PickemMessages.oracleTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        oracle.displayName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${oracle.correct}/${oracle.picksGraded} · '
                        '${PickemMessages.accuracyLabel(oracle.accuracyPct)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('#')),
                DataColumn(label: Text('Manager')),
                DataColumn(label: Text('Treffer'), numeric: true),
                DataColumn(label: Text('Quote'), numeric: true),
              ],
              rows: [
                for (var i = 0; i < standings.length; i++)
                  DataRow(
                    selected: i == 0,
                    cells: [
                      DataCell(Text('${i + 1}')),
                      DataCell(
                        Text(
                          standings[i].displayName,
                          style: i == 0
                              ? const TextStyle(fontWeight: FontWeight.w700)
                              : null,
                        ),
                      ),
                      DataCell(
                        Text(
                          '${standings[i].correct}/${standings[i].picksGraded}',
                        ),
                      ),
                      DataCell(
                        Text(
                          PickemMessages.accuracyLabel(
                            standings[i].accuracyPct,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
