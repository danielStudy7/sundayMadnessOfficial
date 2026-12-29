import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';

enum SpieltagTab { duels, tips, evaluation }

/// Unter-Navigation im Bereich Spieltag: Duelle, Tipps, Auswertung.
class SpieltagTabs extends StatelessWidget {
  const SpieltagTabs({
    required this.leagueId,
    required this.selected,
    super.key,
  });

  final String leagueId;
  final SpieltagTab selected;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: selected.index,
      child: TabBar(
        onTap: (index) {
          switch (SpieltagTab.values[index]) {
            case SpieltagTab.duels:
              context.go(AppRoutes.leagueMatchups(leagueId));
            case SpieltagTab.tips:
              context.go(AppRoutes.leaguePickem(leagueId));
            case SpieltagTab.evaluation:
              context.go(AppRoutes.leaguePickemEvaluation(leagueId));
          }
        },
        tabs: const [
          Tab(text: 'Duelle'),
          Tab(text: 'Tipps'),
          Tab(text: 'Auswertung'),
        ],
      ),
    );
  }
}

/// Hält den TabController für [SpieltagTabs].
class SpieltagTabsHost extends StatefulWidget {
  const SpieltagTabsHost({
    required this.leagueId,
    required this.selected,
    required this.child,
    super.key,
  });

  final String leagueId;
  final SpieltagTab selected;
  final Widget child;

  @override
  State<SpieltagTabsHost> createState() => _SpieltagTabsHostState();
}

class _SpieltagTabsHostState extends State<SpieltagTabsHost>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.selected.index,
    );
  }

  @override
  void didUpdateWidget(covariant SpieltagTabsHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _controller.index = widget.selected.index;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _controller,
          onTap: (index) {
            switch (SpieltagTab.values[index]) {
              case SpieltagTab.duels:
                context.go(AppRoutes.leagueMatchups(widget.leagueId));
              case SpieltagTab.tips:
                context.go(AppRoutes.leaguePickem(widget.leagueId));
              case SpieltagTab.evaluation:
                context.go(AppRoutes.leaguePickemEvaluation(widget.leagueId));
            }
          },
          tabs: const [
            Tab(text: 'Duelle'),
            Tab(text: 'Tipps'),
            Tab(text: 'Auswertung'),
          ],
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
