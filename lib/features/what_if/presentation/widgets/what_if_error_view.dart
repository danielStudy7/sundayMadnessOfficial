import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/what_if/domain/failures/what_if_failure.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';

class WhatIfErrorView extends StatelessWidget {
  const WhatIfErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error is WhatIfFailure
        ? WhatIfMessages.forFailure(error as WhatIfFailure)
        : WhatIfMessages.forFailure(const WhatIfUnknownFailure());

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
