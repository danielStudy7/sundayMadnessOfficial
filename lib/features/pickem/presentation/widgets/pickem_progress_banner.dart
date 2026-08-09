import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';

class PickemProgressBanner extends StatelessWidget {
  const PickemProgressBanner({
    required this.picked,
    required this.total,
    super.key,
  });

  final int picked;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final complete = total > 0 && picked >= total;
    final progress = total == 0 ? 0.0 : picked / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  complete
                      ? Icons.check_circle_outline
                      : Icons.sports_score_outlined,
                  color: complete
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    PickemMessages.progress(picked, total),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
