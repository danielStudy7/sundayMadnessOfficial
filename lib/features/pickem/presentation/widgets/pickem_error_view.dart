import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';

class PickemErrorView extends StatelessWidget {
  const PickemErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error is PickemFailure
        ? PickemMessages.forFailure(error as PickemFailure)
        : PickemMessages.forFailure(const PickemUnknownFailure());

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
