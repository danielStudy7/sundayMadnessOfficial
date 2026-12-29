import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';

enum StatsSectionTab { allTime, goat, luck, rivalries, headToHead, whatIf }

/// Stats-Unternavigation. All-Time bleibt erhalten, Toilet Bowl nicht.
class StatsSectionTabs extends StatelessWidget {
  const StatsSectionTabs({required this.controller, super.key});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: const [
        Tab(text: 'All-Time'),
        Tab(text: 'GOAT'),
        Tab(text: 'Luck'),
        Tab(text: 'Rivalitäten'),
        Tab(text: 'Head-to-Head'),
        Tab(text: 'Was-wäre-wenn'),
      ],
    );
  }
}

void goStatsSection(
  BuildContext context,
  String leagueId,
  StatsSectionTab tab,
) {
  switch (tab) {
    case StatsSectionTab.headToHead:
      context.go(AppRoutes.leagueHeadToHead(leagueId));
    case StatsSectionTab.whatIf:
      context.go(AppRoutes.leagueWhatIf(leagueId));
    default:
      context.go(AppRoutes.leagueStats(leagueId));
  }
}
