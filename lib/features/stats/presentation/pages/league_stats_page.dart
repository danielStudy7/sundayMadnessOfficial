import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/stats/presentation/providers/stats_providers.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/goat_leaderboard.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/luck_index_chart.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/rivalries_list.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_error_view.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/toilet_bowl_list.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Liga-Statistiken: GOAT, Luck Index, Toilet Bowl, Rivalitäten.
class LeagueStatsPage extends ConsumerWidget {
  const LeagueStatsPage({required this.leagueId, super.key});

  static const String routeName = 'league-stats';

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(leagueStatsProvider(leagueId));

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistiken'),
          leading: IconButton(
            tooltip: 'Zum Dashboard',
            onPressed: () => context.go(AppRoutes.leagueDashboard(leagueId)),
            icon: const Icon(Icons.arrow_back),
          ),
          actions: const [AccountMenuButton()],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'GOAT'),
              Tab(text: 'Luck'),
              Tab(text: 'Toilet Bowl'),
              Tab(text: 'Rivalitäten'),
            ],
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            // TabBarView nestet die scrollbaren Tab-Inhalte tiefer.
            notificationPredicate: (notification) =>
                notification.depth == 2 || notification.depth == 0,
            onRefresh: () async {
              ref.invalidate(leagueStatsProvider(leagueId));
              try {
                await ref.read(leagueStatsProvider(leagueId).future);
              } on Object {
                // Fehler steckt im AsyncValue.
              }
            },
            child: statsAsync.when(
              loading: () => const AppLoadingView(),
              error: (error, _) => StatsErrorView(
                error: error,
                onRetry: () => ref.invalidate(leagueStatsProvider(leagueId)),
              ),
              data: (stats) => TabBarView(
                children: [
                  GoatLeaderboard(rows: stats.goatRanking),
                  LuckIndexChart(rows: stats.luckIndex),
                  ToiletBowlList(rows: stats.toiletBowl),
                  RivalriesList(rows: stats.rivalries),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
