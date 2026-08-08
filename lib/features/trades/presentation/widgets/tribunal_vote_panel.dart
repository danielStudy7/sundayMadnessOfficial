import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_side.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';

/// Drei Abstimmungsoptionen: Seite A / Seite B / Fairer Deal + Kommentar.
class TribunalVotePanel extends StatelessWidget {
  const TribunalVotePanel({
    required this.sides,
    required this.selectedWinnerManagerId,
    required this.fairSelected,
    required this.commentController,
    required this.hasVoted,
    required this.savedWinnerManagerId,
    required this.savedFair,
    required this.isSubmitting,
    required this.onSelectSide,
    required this.onSelectFair,
    required this.onSubmit,
    super.key,
  });

  final List<BlindTradeSide> sides;

  /// `null` wenn Fairer Deal oder noch keine Auswahl.
  final String? selectedWinnerManagerId;
  final bool fairSelected;
  final TextEditingController commentController;
  final bool hasVoted;
  final String? savedWinnerManagerId;
  final bool savedFair;
  final bool isSubmitting;
  final ValueChanged<String> onSelectSide;
  final VoidCallback onSelectFair;
  final VoidCallback onSubmit;

  bool get _hasSelection => fairSelected || selectedWinnerManagerId != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          TradeMessages.voteHint,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final side in sides) ...[
          _VoteOptionTile(
            label: side.displayName,
            selected:
                !fairSelected && selectedWinnerManagerId == side.managerId,
            isSavedVote: hasVoted &&
                !savedFair &&
                savedWinnerManagerId == side.managerId,
            onTap: isSubmitting ? null : () => onSelectSide(side.managerId),
          ),
          const SizedBox(height: 8),
        ],
        _VoteOptionTile(
          label: TradeMessages.fairDeal,
          selected: fairSelected,
          isSavedVote: hasVoted && savedFair,
          icon: Icons.balance_outlined,
          onTap: isSubmitting ? null : onSelectFair,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: commentController,
          enabled: !isSubmitting,
          maxLines: 2,
          maxLength: 280,
          decoration: const InputDecoration(
            hintText: TradeMessages.commentHint,
            counterText: '',
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: (!_hasSelection || isSubmitting) ? null : onSubmit,
          icon: isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  hasVoted ? Icons.edit_outlined : Icons.how_to_vote_outlined,
                ),
          label: Text(
            hasVoted ? TradeMessages.changeVote : TradeMessages.castVote,
          ),
        ),
      ],
    );
  }
}

class _VoteOptionTile extends StatelessWidget {
  const _VoteOptionTile({
    required this.label,
    required this.selected,
    required this.isSavedVote,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final bool isSavedVote;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.16)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                size: 22,
              ),
              const SizedBox(width: 12),
              if (icon != null) ...[
                Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSavedVote)
                Chip(
                  label: const Text(TradeMessages.yourVote),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.zero,
                  labelStyle: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
