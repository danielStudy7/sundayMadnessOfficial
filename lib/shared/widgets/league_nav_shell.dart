import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_access.dart';

/// Ein Bereich innerhalb einer Liga, erreichbar über die Liga-Navigation.
class LeagueNavDestination {
  const LeagueNavDestination({
    required this.label,
    required this.icon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final String path;
}

/// Alle Liga-Bereiche in Navigationsreihenfolge.
///
/// „Saisons“ ist eine Verwaltungsseite und taucht nur für Owner/Admins auf.
List<LeagueNavDestination> leagueNavDestinations(
  String leagueId, {
  required bool canManage,
}) {
  return [
    LeagueNavDestination(
      label: 'Feed',
      icon: Icons.dynamic_feed_outlined,
      path: AppRoutes.leagueFeed(leagueId),
    ),
    LeagueNavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      path: AppRoutes.leagueDashboard(leagueId),
    ),
    LeagueNavDestination(
      label: 'Spieltage',
      icon: Icons.event_available_outlined,
      path: AppRoutes.leagueMatchups(leagueId),
    ),
    LeagueNavDestination(
      label: 'Statistiken',
      icon: Icons.bar_chart_outlined,
      path: AppRoutes.leagueStats(leagueId),
    ),
    LeagueNavDestination(
      label: 'Head-to-Head',
      icon: Icons.sports_kabaddi_outlined,
      path: AppRoutes.leagueHeadToHead(leagueId),
    ),
    LeagueNavDestination(
      label: 'Wochentipps',
      icon: Icons.sports_score_outlined,
      path: AppRoutes.leaguePickem(leagueId),
    ),
    LeagueNavDestination(
      label: 'Was-wäre-wenn',
      icon: Icons.alt_route_outlined,
      path: AppRoutes.leagueWhatIf(leagueId),
    ),
    LeagueNavDestination(
      label: 'Trades',
      icon: Icons.swap_horiz,
      path: AppRoutes.leagueTrades(leagueId),
    ),
    LeagueNavDestination(
      label: 'Mitglieder',
      icon: Icons.group_outlined,
      path: AppRoutes.leagueMembers(leagueId),
    ),
    if (canManage)
      LeagueNavDestination(
        label: 'Saisons',
        icon: Icons.calendar_month_outlined,
        path: AppRoutes.leagueSeasons(leagueId),
      ),
  ];
}

/// Liest die Liga-ID aus einem Pfad der Form `/league/<id>/…`.
String? leagueIdFromLocation(String location) {
  final segments = Uri.parse(location).pathSegments;
  if (segments.length < 2 || segments.first != 'league') {
    return null;
  }
  final id = segments[1];
  return id.isEmpty ? null : id;
}

/// Rahmen um alle Liga-Hauptseiten mit der Navigation durch die Bereiche.
///
/// Schmale Fenster bekommen eine horizontal scrollbare Leiste unten, breite
/// eine [NavigationRail] links. Die Seite selbst bringt weiterhin ihre eigene
/// [AppBar], ihren FAB und ihre Tabs mit.
class LeagueNavShell extends ConsumerWidget {
  const LeagueNavShell({
    required this.location,
    required this.child,
    super.key,
  });

  /// Der aktuelle Pfad ohne Query — bestimmt den aktiven Eintrag.
  final String location;

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leagueId = leagueIdFromLocation(location);
    if (leagueId == null) {
      return child;
    }

    final destinations = leagueNavDestinations(
      leagueId,
      canManage: watchCanManageLeague(ref, leagueId),
    );
    final selected = destinations.indexWhere((d) => d.path == location);
    final selectedIndex = selected < 0 ? null : selected;

    void onSelected(int index) => context.go(destinations[index].path);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!AppBreakpoints.isMediumOrUp(constraints.maxWidth)) {
          return Scaffold(
            body: child,
            bottomNavigationBar: _LeagueNavBar(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              _LeagueNavRail(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
                extended: AppBreakpoints.isExpanded(constraints.maxWidth),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}

/// Scrollbare Navigationsleiste am unteren Rand schmaler Fenster.
class _LeagueNavBar extends StatefulWidget {
  const _LeagueNavBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<LeagueNavDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_LeagueNavBar> createState() => _LeagueNavBarState();
}

class _LeagueNavBarState extends State<_LeagueNavBar> {
  /// Pro Ziel ein Key, damit der aktive Eintrag sichtbar gescrollt werden kann.
  final _itemKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant _LeagueNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _scheduleReveal();
    }
  }

  void _scheduleReveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
  }

  /// Holt den aktiven Eintrag in den sichtbaren Bereich — sonst wäre nach
  /// einem Sprung ans Ende der Liste nicht erkennbar, wo man gerade steht.
  void _revealSelected() {
    if (!mounted) {
      return;
    }
    final index = widget.selectedIndex;
    if (index == null) {
      return;
    }
    final itemContext = _itemKeys[widget.destinations[index].path]?.currentContext;
    if (itemContext == null) {
      return;
    }
    Scrollable.ensureVisible(
      itemContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                for (var i = 0; i < widget.destinations.length; i++)
                  _LeagueNavBarItem(
                    key: _itemKeys.putIfAbsent(
                      widget.destinations[i].path,
                      GlobalKey.new,
                    ),
                    destination: widget.destinations[i],
                    selected: i == widget.selectedIndex,
                    onTap: () => widget.onSelected(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeagueNavBarItem extends StatelessWidget {
  const _LeagueNavBarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final LeagueNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground =
        selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    final radius = BorderRadius.circular(12);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Semantics(
            selected: selected,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(destination.icon, size: 22, color: foreground),
                  const SizedBox(height: 4),
                  Text(
                    destination.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertikale Navigation für breite Fenster.
class _LeagueNavRail extends StatelessWidget {
  const _LeagueNavRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
  });

  static const double _collapsedWidth = 96;
  static const double _extendedWidth = 216;

  final List<LeagueNavDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelStyle = theme.textTheme.labelSmall;

    return SizedBox(
      width: extended ? _extendedWidth : _collapsedWidth,
      child: LayoutBuilder(
        // Zehn Ziele passen auf niedrigen Fenstern nicht mehr untereinander,
        // darum darf die Rail scrollen statt zu überlaufen.
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: NavigationRail(
                extended: extended,
                minWidth: _collapsedWidth,
                minExtendedWidth: _extendedWidth,
                labelType: extended ? null : NavigationRailLabelType.all,
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelected,
                selectedLabelTextStyle: labelStyle?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelTextStyle: labelStyle?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                destinations: [
                  for (final destination in destinations)
                    NavigationRailDestination(
                      icon: Icon(destination.icon),
                      label: Text(
                        destination.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
