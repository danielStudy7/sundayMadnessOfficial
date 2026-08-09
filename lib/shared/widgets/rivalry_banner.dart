import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/features/interactions/presentation/utils/interactions_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Rivalen-Banner: anstehendes Duell oder ärgster Rivale → tippbar zu H2H.
class RivalryBanner extends ConsumerWidget {
  const RivalryBanner({required this.leagueId, super.key});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(rivalryBannerProvider(leagueId));

    return async.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: AppLoadingIndicator.small()),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (info) {
        if (info == null) {
          return const SizedBox.shrink();
        }
        return _RivalryBannerCard(
          leagueId: leagueId,
          info: info,
        );
      },
    );
  }
}

class _RivalryBannerCard extends ConsumerWidget {
  const _RivalryBannerCard({
    required this.leagueId,
    required this.info,
  });

  final String leagueId;
  final RivalryBannerInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = info.isUpcomingDuel
        ? InteractionsMessages.rivalryUpcomingTitle
        : InteractionsMessages.rivalryFallbackTitle;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openHeadToHead(ref, context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: scheme.surfaceContainerHighest,
                foregroundImage: info.opponentAvatarUrl == null
                    ? null
                    : NetworkImage(info.opponentAvatarUrl!),
                child: Text(
                  info.opponentInitial,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (info.isUpcomingDuel && info.upcomingWeek != null)
                          Text(
                            InteractionsMessages.upcomingWeekLabel(
                              info.upcomingWeek!,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.opponentName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (info.hasHistory) ...[
                      const SizedBox(height: 6),
                      Text(
                        InteractionsMessages.recordLabel(
                          wins: info.wins,
                          losses: info.losses,
                          opponentName: info.opponentName,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.secondary,
                        ),
                      ),
                      if (info.avgPf != null && info.avgPa != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          InteractionsMessages.avgPointsLine(
                            avgPf: info.avgPf!,
                            avgPa: info.avgPa!,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (info.hasLastMeeting) ...[
                        const SizedBox(height: 4),
                        Text(
                          InteractionsMessages.lastMeetingLine(
                            year: info.lastMeetingYear!,
                            week: info.lastMeetingWeek!,
                            pf: info.lastPf!,
                            pa: info.lastPa!,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ] else ...[
                      const SizedBox(height: 6),
                      Text(
                        InteractionsMessages.rivalryEmpty,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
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
