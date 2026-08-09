import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/providers/feed_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/presentation/providers/what_if_providers.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';
import 'package:sunday_madness_official/features/what_if/presentation/widgets/what_if_empty_state.dart';
import 'package:sunday_madness_official/features/what_if/presentation/widgets/what_if_error_view.dart';
import 'package:sunday_madness_official/features/what_if/presentation/widgets/what_if_schedule_chart.dart';
import 'package:sunday_madness_official/features/what_if/presentation/widgets/what_if_schedule_matrix.dart';
import 'package:sunday_madness_official/features/what_if/presentation/widgets/what_if_summary_card.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Was-wäre-wenn: echte Bilanz vs. Alternativ-Spielpläne.
class WhatIfPage extends ConsumerStatefulWidget {
  const WhatIfPage({required this.leagueId, super.key});

  static const String routeName = 'league-what-if';

  final String leagueId;

  @override
  ConsumerState<WhatIfPage> createState() => _WhatIfPageState();
}

class _WhatIfPageState extends ConsumerState<WhatIfPage> {
  var _sharing = false;

  @override
  Widget build(BuildContext context) {
    final leagueId = widget.leagueId;
    final seasonsAsync = ref.watch(whatIfSeasonsProvider(leagueId));

    return Scaffold(
      appBar: AppBar(
        title: const Text(WhatIfMessages.title),
        leading: IconButton(
          tooltip: 'Zum Feed',
          onPressed: () => context.go(AppRoutes.leagueFeed(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: seasonsAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => WhatIfErrorView(
            error: error,
            onRetry: () => ref.invalidate(whatIfSeasonsProvider(leagueId)),
          ),
          data: (seasons) {
            if (seasons.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: WhatIfEmptyState(
                  icon: Icons.calendar_month_outlined,
                  title: WhatIfMessages.emptySeasonsTitle,
                  body: WhatIfMessages.emptySeasonsBody,
                ),
              );
            }

            final seasonId = ref
                    .watch(effectiveWhatIfSeasonIdProvider(leagueId))
                    .valueOrNull ??
                seasons.first.id;
            final selected = seasons.firstWhere(
              (s) => s.id == seasonId,
              orElse: () => seasons.first,
            );

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _SeasonSelector(
                    seasons: seasons,
                    selected: selected,
                    onSelected: (id) {
                      ref
                          .read(selectedSeasonIdProvider(leagueId).notifier)
                          .state = id;
                      ref
                          .read(
                            selectedWhatIfManagerIdProvider(leagueId).notifier,
                          )
                          .state = null;
                    },
                  ),
                ),
                Expanded(
                  child: _WhatIfBody(
                    leagueId: leagueId,
                    seasonId: selected.id,
                    year: selected.year,
                    sharing: _sharing,
                    onShare: _share,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _share({
    required String managerName,
    required int year,
    required WhatIfSummary summary,
  }) async {
    if (_sharing) {
      return;
    }
    setState(() => _sharing = true);
    try {
      final text = WhatIfMessages.shareText(
        managerName: managerName,
        year: year,
        summary: summary,
      );
      await ref
          .read(feedControllerProvider(widget.leagueId).notifier)
          .createPost(text);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(WhatIfMessages.shared)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(WhatIfMessages.shareFailed)),
      );
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }
}

class _SeasonSelector extends StatelessWidget {
  const _SeasonSelector({
    required this.seasons,
    required this.selected,
    required this.onSelected,
  });

  final List<WhatIfSeasonOption> seasons;
  final WhatIfSeasonOption selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // ignore: deprecated_member_use
      value: selected.id,
      decoration: const InputDecoration(
        labelText: WhatIfMessages.seasonLabel,
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: [
        for (final season in seasons)
          DropdownMenuItem(
            value: season.id,
            child: Text('${season.year}'),
          ),
      ],
      onChanged: (id) {
        if (id != null) {
          onSelected(id);
        }
      },
    );
  }
}

class _WhatIfBody extends ConsumerWidget {
  const _WhatIfBody({
    required this.leagueId,
    required this.seasonId,
    required this.year,
    required this.sharing,
    required this.onShare,
  });

  final String leagueId;
  final String seasonId;
  final int year;
  final bool sharing;
  final Future<void> Function({
    required String managerName,
    required int year,
    required WhatIfSummary summary,
  }) onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasFinalAsync = ref.watch(whatIfHasFinalMatchupsProvider(seasonId));
    final managersAsync = ref.watch(whatIfManagersProvider(seasonId));

    return hasFinalAsync.when(
      loading: () => const AppLoadingView(),
      error: (error, _) => WhatIfErrorView(
        error: error,
        onRetry: () =>
            ref.invalidate(whatIfHasFinalMatchupsProvider(seasonId)),
      ),
      data: (hasFinal) {
        if (!hasFinal) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: WhatIfEmptyState(
              icon: Icons.sports_football_outlined,
              title: WhatIfMessages.emptyFinalTitle,
              body: WhatIfMessages.emptyFinalBody,
            ),
          );
        }

        return managersAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => WhatIfErrorView(
            error: error,
            onRetry: () => ref.invalidate(whatIfManagersProvider(seasonId)),
          ),
          data: (managers) {
            if (managers.isEmpty) {
              return const SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: WhatIfEmptyState(
                  icon: Icons.people_outline,
                  title: WhatIfMessages.emptyManagersTitle,
                  body: WhatIfMessages.emptyManagersBody,
                ),
              );
            }

            final selectedId =
                ref.watch(selectedWhatIfManagerIdProvider(leagueId));
            final myManagerId =
                ref.watch(currentManagerIdProvider).valueOrNull;
            final manager = _resolveManager(
              managers,
              selectedId ?? myManagerId,
            );

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: manager.id,
                    decoration: const InputDecoration(
                      labelText: WhatIfMessages.managerLabel,
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final m in managers)
                        DropdownMenuItem(
                          value: m.id,
                          child: Text(m.displayName),
                        ),
                    ],
                    onChanged: (id) {
                      ref
                          .read(
                            selectedWhatIfManagerIdProvider(leagueId).notifier,
                          )
                          .state = id;
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _WhatIfResults(
                    leagueId: leagueId,
                    seasonId: seasonId,
                    year: year,
                    manager: manager,
                    sharing: sharing,
                    onShare: onShare,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  WhatIfManager _resolveManager(
    List<WhatIfManager> managers,
    String? selectedId,
  ) {
    if (selectedId != null) {
      for (final manager in managers) {
        if (manager.id == selectedId) {
          return manager;
        }
      }
    }
    return managers.first;
  }
}

class _WhatIfResults extends ConsumerWidget {
  const _WhatIfResults({
    required this.leagueId,
    required this.seasonId,
    required this.year,
    required this.manager,
    required this.sharing,
    required this.onShare,
  });

  final String leagueId;
  final String seasonId;
  final int year;
  final WhatIfManager manager;
  final bool sharing;
  final Future<void> Function({
    required String managerName,
    required int year,
    required WhatIfSummary summary,
  }) onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (seasonId: seasonId, managerId: manager.id);
    final summaryAsync = ref.watch(whatIfSummaryProvider(query));
    final scheduleAsync = ref.watch(whatIfScheduleProvider(query));
    final sortMode = ref.watch(whatIfSortModeProvider(leagueId));

    return summaryAsync.when(
      loading: () => const AppLoadingView(),
      error: (error, _) => WhatIfErrorView(
        error: error,
        onRetry: () {
          ref.invalidate(whatIfSummaryProvider(query));
          ref.invalidate(whatIfScheduleProvider(query));
        },
      ),
      data: (summary) {
        if (summary == null) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: WhatIfEmptyState(
              icon: Icons.query_stats_outlined,
              title: WhatIfMessages.emptySummaryTitle,
              body: WhatIfMessages.emptySummaryBody,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(whatIfSummaryProvider(query));
            ref.invalidate(whatIfScheduleProvider(query));
            await Future.wait([
              ref.read(whatIfSummaryProvider(query).future),
              ref.read(whatIfScheduleProvider(query).future),
            ]);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      manager.displayName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: WhatIfMessages.shareTooltip,
                    onPressed: sharing
                        ? null
                        : () => onShare(
                              managerName: manager.displayName,
                              year: year,
                              summary: summary,
                            ),
                    icon: sharing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.ios_share_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WhatIfSummaryCard(summary: summary),
              const SizedBox(height: 16),
              ...scheduleAsync.when(
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (error, _) => [
                  WhatIfErrorView(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(whatIfScheduleProvider(query)),
                  ),
                ],
                data: (rows) {
                  if (rows.isEmpty) {
                    return const [
                      WhatIfEmptyState(
                        icon: Icons.table_rows_outlined,
                        title: WhatIfMessages.emptySummaryTitle,
                        body: WhatIfMessages.emptySummaryBody,
                      ),
                    ];
                  }
                  return [
                    WhatIfScheduleChart(
                      rows: rows,
                      actualWins: summary.actualWins,
                    ),
                    const SizedBox(height: 16),
                    WhatIfScheduleMatrix(
                      rows: rows,
                      sortMode: sortMode,
                      onSortChanged: (mode) {
                        ref
                            .read(whatIfSortModeProvider(leagueId).notifier)
                            .state = mode;
                      },
                    ),
                  ];
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
