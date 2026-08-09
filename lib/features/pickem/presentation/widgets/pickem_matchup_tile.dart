import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';

/// Zwei Auswahl-Kacheln (Heim/Auswärts) inkl. anonymer Tip-Quote.
class PickemMatchupTile extends StatelessWidget {
  const PickemMatchupTile({
    required this.matchup,
    required this.isSaving,
    required this.onPick,
    this.onEnterResult,
    super.key,
  });

  final PickemOpenMatchup matchup;
  final bool isSaving;
  final ValueChanged<String> onPick;
  final VoidCallback? onEnterResult;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPick = matchup.picksOpen && !isSaving;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    matchup.isFinal
                        ? '${_formatPts(matchup.homePoints)}'
                            ' : '
                            '${_formatPts(matchup.awayPoints)}'
                        : (matchup.picksOpen ? 'Offen' : 'Gesperrt'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (matchup.hasPicked)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      Icons.check,
                      size: 16,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                    label: const Text('Getippt'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PickSideButton(
                    label: matchup.homeName,
                    selected: matchup.pickedHome,
                    enabled: canPick,
                    percentLabel: PickemMessages.percentLabel(matchup.homeShare),
                    oddsLabel: PickemMessages.oddsLabel(matchup.homeOdds),
                    share: matchup.homeShare,
                    hasCommunityPicks: matchup.totalPicks > 0,
                    onTap: () => onPick(matchup.homeManagerId),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'vs',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: _PickSideButton(
                    label: matchup.awayName,
                    selected: matchup.pickedAway,
                    enabled: canPick,
                    percentLabel: PickemMessages.percentLabel(matchup.awayShare),
                    oddsLabel: PickemMessages.oddsLabel(matchup.awayOdds),
                    share: matchup.awayShare,
                    hasCommunityPicks: matchup.totalPicks > 0,
                    onTap: () => onPick(matchup.awayManagerId),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              PickemMessages.communityPicksLabel(matchup.totalPicks),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onEnterResult != null && !matchup.isFinal) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: isSaving ? null : onEnterResult,
                  icon: const Icon(Icons.edit_note_outlined, size: 18),
                  label: const Text('Ergebnis'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatPts(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }
}

class _PickSideButton extends StatelessWidget {
  const _PickSideButton({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.percentLabel,
    required this.oddsLabel,
    required this.share,
    required this.hasCommunityPicks,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final String percentLabel;
  final String oddsLabel;
  final double share;
  final bool hasCommunityPicks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: enabled || selected ? 1 : 0.7,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              children: [
                if (selected)
                  Icon(
                    Icons.check_circle,
                    size: 20,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                if (selected) const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                if (hasCommunityPicks) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: share,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    percentLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Quote $oddsLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ] else
                  Text(
                    '–',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
