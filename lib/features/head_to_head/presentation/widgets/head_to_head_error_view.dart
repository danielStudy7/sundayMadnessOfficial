import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/failures/head_to_head_failure.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/utils/head_to_head_messages.dart';

/// Fehleranzeige mit optionalem Retry für Head-to-Head.
class HeadToHeadErrorView extends StatelessWidget {
  const HeadToHeadErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = error is HeadToHeadFailure
        ? HeadToHeadMessages.forFailure(error as HeadToHeadFailure)
        : HeadToHeadMessages.forFailure(const HeadToHeadUnknownFailure());

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Erneut versuchen'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
