import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/features/interactions/presentation/utils/interactions_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Fakt des Tages: RPC `random_league_fact` mit Würfel-Button.
class FactOfTheDay extends ConsumerWidget {
  const FactOfTheDay({required this.leagueId, super.key});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dailyFactProvider(leagueId));

    return async.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: AppLoadingIndicator.small()),
        ),
      ),
      error: (error, _) => _FactErrorCard(
        error: error,
        onRetry: () => ref.invalidate(dailyFactProvider(leagueId)),
      ),
      data: (fact) {
        if (fact == null) {
          return const SizedBox.shrink();
        }
        return _FactCard(
          fact: fact,
          onReroll: () => ref.invalidate(dailyFactProvider(leagueId)),
        );
      },
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({
    required this.fact,
    required this.onReroll,
  });

  final DailyLeagueFact fact;
  final VoidCallback onReroll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.format_quote,
              color: scheme.secondary,
              size: 28,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    InteractionsMessages.factTitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fact.fact,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: InteractionsMessages.factRefreshTooltip,
              onPressed: onReroll,
              icon: const Icon(Icons.casino_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactErrorCard extends StatelessWidget {
  const _FactErrorCard({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = error is InteractionsFailure
        ? InteractionsMessages.forFailure(error as InteractionsFailure)
        : InteractionsMessages.forFailure(const InteractionsUnknownFailure());

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: InteractionsMessages.factRefreshTooltip,
              onPressed: onRetry,
              icon: const Icon(Icons.casino_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
