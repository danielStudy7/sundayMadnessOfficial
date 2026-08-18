import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';

class SeasonErrorView extends StatelessWidget {
  const SeasonErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error is SeasonFailure
        ? SeasonMessages.forFailure(error as SeasonFailure)
        : SeasonMessages.forFailure(const SeasonUnknownFailure());

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Erneut versuchen'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
