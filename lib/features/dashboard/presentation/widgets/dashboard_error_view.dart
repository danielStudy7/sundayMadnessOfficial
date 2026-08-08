import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/dashboard/domain/failures/dashboard_failure.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/utils/dashboard_messages.dart';

/// Fehleranzeige mit optionalem Retry für das Liga-Dashboard.
class DashboardErrorView extends StatelessWidget {
  const DashboardErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = error is DashboardFailure
        ? DashboardMessages.forFailure(error as DashboardFailure)
        : DashboardMessages.forFailure(const DashboardUnknownFailure());
    final detail = error is DashboardFailure ? null : error.toString();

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
              if (detail != null && detail.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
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
