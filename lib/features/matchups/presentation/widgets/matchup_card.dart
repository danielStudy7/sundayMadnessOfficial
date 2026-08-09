import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';

class MatchupCard extends StatelessWidget {
  const MatchupCard({
    required this.matchup,
    this.onTap,
    super.key,
  });

  final SpieltagMatchup matchup;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusLabel = matchup.isFinal
        ? MatchupMessages.finalMatchup
        : MatchupMessages.openMatchup;
    final score = matchup.isFinal
        ? MatchupMessages.scoreLine(matchup.homePoints, matchup.awayPoints)
        : 'vs';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${matchup.homeName}  $score  ${matchup.awayName}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Chip(
                    label: Text(statusLabel),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              if (matchup.isPlayoff || matchup.isConsolation) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (matchup.isPlayoff)
                      Chip(
                        label: const Text(MatchupMessages.playoff),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    if (matchup.isConsolation)
                      Chip(
                        label: const Text(MatchupMessages.consolation),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
