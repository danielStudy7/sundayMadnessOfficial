import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/league_fact_builder.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/features/interactions/presentation/utils/interactions_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Fakt des Tages aus Ligadaten, mit Dashboard-Fallback ohne Fehlerkarte.
class FactOfTheDay extends ConsumerWidget {
  const FactOfTheDay({required this.leagueId, super.key});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dailyFactProvider(leagueId));
    final dashboard = ref.watch(dashboardProvider(leagueId)).asData?.value;

    DailyLeagueFact? fallbackFact() {
      if (dashboard == null) {
        return null;
      }
      return LeagueFactBuilder.pick(
        LeagueFactBuilder.fromDashboard(dashboard),
        seed: leagueId.hashCode,
      );
    }

    return async.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: AppLoadingIndicator.small()),
        ),
      ),
      error: (_, _) {
        final fallback = fallbackFact();
        if (fallback == null) {
          return const SizedBox.shrink();
        }
        return _FactCard(
          fact: fallback,
          onReroll: () => ref.invalidate(dailyFactProvider(leagueId)),
        );
      },
      data: (fact) {
        final resolved = fact ?? fallbackFact();
        if (resolved == null) {
          return const SizedBox.shrink();
        }
        return _FactCard(
          fact: resolved,
          onReroll: () => ref.invalidate(dailyFactProvider(leagueId)),
        );
      },
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.fact, required this.onReroll});

  final DailyLeagueFact fact;
  final VoidCallback onReroll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    InteractionsMessages.factTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text('„${fact.fact}“', style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: InteractionsMessages.factRefreshTooltip,
              onPressed: onReroll,
              style: IconButton.styleFrom(
                minimumSize: const Size(44, 44),
                backgroundColor: scheme.surfaceContainerHigh,
              ),
              icon: const Icon(Icons.casino_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
