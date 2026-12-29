import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/features/interactions/presentation/utils/interactions_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';
import 'package:sunday_madness_official/shared/widgets/route_line.dart';
import 'package:sunday_madness_official/shared/widgets/score_tiles.dart';
import 'package:sunday_madness_official/shared/widgets/side_mark.dart';
import 'package:sunday_madness_official/shared/widgets/yard_field.dart';

/// Rivalen-Banner: anstehendes Duell oder ärgster Rivale → tippbar zu H2H.
class RivalryBanner extends ConsumerWidget {
  const RivalryBanner({required this.leagueId, super.key});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(rivalryBannerProvider(leagueId));

    return async.when(
      loading: () =>
          const YardField(child: Center(child: AppLoadingIndicator.small())),
      error: (_, _) => const SizedBox.shrink(),
      data: (info) {
        if (info == null) {
          return const SizedBox.shrink();
        }
        return _RivalryBannerCard(leagueId: leagueId, info: info);
      },
    );
  }
}

class _RivalryBannerCard extends ConsumerWidget {
  const _RivalryBannerCard({required this.leagueId, required this.info});

  final String leagueId;
  final RivalryBannerInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final title = info.isUpcomingDuel
        ? 'Dein nächstes Duell'
        : InteractionsMessages.rivalryFallbackTitle;

    return YardField(
      child: InkWell(
        onTap: () => _openHeadToHead(ref, context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
                if (info.isUpcomingDuel && info.upcomingWeek != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Woche ${info.upcomingWeek}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const SideMark.home(),
                const SizedBox(width: 8),
                Expanded(child: Text('Du', style: theme.textTheme.titleLarge)),
                const RouteLine(width: 72, height: 28),
                Expanded(
                  child: Text(
                    info.opponentName,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 8),
                const SideMark.away(),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: ScoreTiles(
                value: info.hasHistory
                    ? '${info.wins} : ${info.losses}'
                    : '– : –',
                size: ScoreTileSize.hero,
              ),
            ),
            if (info.hasHistory) ...[
              const SizedBox(height: 12),
              Text(
                InteractionsMessages.recordLabel(
                  wins: info.wins,
                  losses: info.losses,
                  opponentName: info.opponentName,
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (info.avgPf != null && info.avgPa != null)
                Text(
                  InteractionsMessages.avgPointsLine(
                    avgPf: info.avgPf!,
                    avgPa: info.avgPa!,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              if (info.hasLastMeeting)
                Text(
                  InteractionsMessages.lastMeetingLine(
                    year: info.lastMeetingYear!,
                    week: info.lastMeetingWeek!,
                    pf: info.lastPf!,
                    pa: info.lastPa!,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
            ] else
              Text(
                InteractionsMessages.rivalryEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.center,
              child: FilledButton.tonal(
                onPressed: () => _openHeadToHead(ref, context),
                child: const Text('Zum Head-to-Head'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openHeadToHead(WidgetRef ref, BuildContext context) {
    ref.read(selectedH2hManagerAProvider(leagueId).notifier).state =
        info.managerId;
    ref.read(selectedH2hManagerBProvider(leagueId).notifier).state =
        info.opponentId;
    context.go(AppRoutes.leagueHeadToHead(leagueId));
  }
}
