import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/shared/widgets/stats_section_tabs.dart';

/// Stats-Tabs, die zwischen Stats-, H2H- und Was-wäre-wenn-Routen wechseln.
class StatsNavTabs extends StatelessWidget {
  const StatsNavTabs({
    required this.leagueId,
    required this.selected,
    super.key,
  });

  final String leagueId;
  final StatsSectionTab selected;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      initialIndex: selected.index,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        onTap: (index) {
          switch (StatsSectionTab.values[index]) {
            case StatsSectionTab.headToHead:
              context.go(AppRoutes.leagueHeadToHead(leagueId));
            case StatsSectionTab.whatIf:
              context.go(AppRoutes.leagueWhatIf(leagueId));
            case StatsSectionTab.allTime:
            case StatsSectionTab.goat:
            case StatsSectionTab.luck:
            case StatsSectionTab.rivalries:
              context.go(AppRoutes.leagueStats(leagueId));
          }
        },
        tabs: const [
          Tab(text: 'All-Time'),
          Tab(text: 'GOAT'),
          Tab(text: 'Luck'),
          Tab(text: 'Rivalitäten'),
          Tab(text: 'Head-to-Head'),
          Tab(text: 'Was-wäre-wenn'),
        ],
      ),
    );
  }
}
