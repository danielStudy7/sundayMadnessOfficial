import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/stats/presentation/providers/stats_providers.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/all_time_stats_table.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/goat_leaderboard.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/luck_index_chart.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/rivalries_list.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';
import 'package:sunday_madness_official/shared/widgets/league_page_layout.dart';
import 'package:sunday_madness_official/shared/widgets/stats_nav_tabs.dart';
import 'package:sunday_madness_official/shared/widgets/stats_section_tabs.dart';

/// Liga-Statistiken: All-Time, GOAT, Luck, Rivalitäten, H2H, Was-wäre-wenn.
class LeagueStatsPage extends ConsumerStatefulWidget {
  const LeagueStatsPage({required this.leagueId, super.key});

  static const String routeName = 'league-stats';

  final String leagueId;

  @override
  ConsumerState<LeagueStatsPage> createState() => _LeagueStatsPageState();
}

class _LeagueStatsPageState extends ConsumerState<LeagueStatsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(leagueStatsProvider(widget.leagueId));

    return LeaguePageLayout(
      title: 'Statistiken',
      tabs: StatsNavTabs(
        leagueId: widget.leagueId,
        selected: StatsSectionTab.values[_tabs.index.clamp(0, 3)],
      ),
      body: RefreshIndicator(
        notificationPredicate: (notification) =>
            notification.depth == 2 || notification.depth == 0,
        onRefresh: () async {
          ref.invalidate(leagueStatsProvider(widget.leagueId));
          try {
            await ref.read(leagueStatsProvider(widget.leagueId).future);
          } on Object {
            // Fehler steckt im AsyncValue.
          }
        },
        child: statsAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => StatsErrorView(
            error: error,
            onRetry: () => ref.invalidate(leagueStatsProvider(widget.leagueId)),
          ),
          data: (stats) => TabBarView(
            controller: _tabs,
            children: [
              AllTimeStatsTable(rows: stats.allTime),
              GoatLeaderboard(rows: stats.goatRanking),
              LuckIndexChart(rows: stats.luckIndex),
              RivalriesList(rows: stats.rivalries),
            ],
          ),
        ),
      ),
    );
  }
}
