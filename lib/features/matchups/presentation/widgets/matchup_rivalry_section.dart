import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';

class MatchupRivalrySection extends StatelessWidget {
  const MatchupRivalrySection({
    required this.homeName,
    required this.awayName,
    required this.snapshot,
    super.key,
  });

  final String homeName;
  final String awayName;
  final MatchupRivalrySnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(MatchupMessages.rivalryTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              MatchupMessages.h2hTitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (snapshot == null || !snapshot!.hasHistory)
              Text(
                MatchupMessages.noHistory,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              Text(
                '$homeName  '
                '${MatchupMessages.recordLine(
                  homeWins: snapshot!.homeWins,
                  awayWins: snapshot!.awayWins,
                  ties: snapshot!.ties,
                )}'
                '  $awayName',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${snapshot!.games} '
                '${snapshot!.games == 1 ? 'Spiel' : 'Spiele'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (snapshot!.avgPfHome != null && snapshot!.avgPaHome != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Ø Punkte: ${MatchupMessages.formatPts(snapshot!.avgPfHome!)} '
                  '/ ${MatchupMessages.formatPts(snapshot!.avgPaHome!)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (snapshot!.lastMeetingWeek != null &&
                  snapshot!.lastMeetingYear != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Letztes Duell: ${snapshot!.lastMeetingYear} '
                  'Woche ${snapshot!.lastMeetingWeek}'
                  '${snapshot!.lastHomePoints != null && snapshot!.lastAwayPoints != null ? ' (${MatchupMessages.scoreLine(snapshot!.lastHomePoints!, snapshot!.lastAwayPoints!)})' : ''}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
