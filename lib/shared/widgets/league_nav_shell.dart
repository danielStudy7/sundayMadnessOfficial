import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/shared/widgets/account_avatar_button.dart';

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

/// Fünf Hauptbereiche laut Design: Feed, Liga, Spieltag, Trades, Stats.
List<LeagueNavDestination> leagueNavDestinations(String leagueId) {
  return [
    LeagueNavDestination(
      label: 'Feed',
      icon: Icons.dynamic_feed_outlined,
      path: AppRoutes.leagueFeed(leagueId),
    ),
    LeagueNavDestination(
      label: 'Liga',
      icon: Icons.shield_outlined,
      path: AppRoutes.leagueDashboard(leagueId),
    ),
    LeagueNavDestination(
      label: 'Spieltag',
      icon: Icons.calendar_month_outlined,
      path: AppRoutes.leagueMatchups(leagueId),
    ),
    LeagueNavDestination(
      label: 'Trades',
      icon: Icons.swap_horiz,
      path: AppRoutes.leagueTrades(leagueId),
    ),
    LeagueNavDestination(
      label: 'Stats',
      icon: Icons.bar_chart_outlined,
      path: AppRoutes.leagueStats(leagueId),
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

int leagueNavIndexForLocation(String location, String leagueId) {
  final path = Uri.parse(location).path;
  if (path.startsWith(AppRoutes.leagueFeed(leagueId))) {
    return 0;
  }
  if (path.startsWith(AppRoutes.leagueMatchups(leagueId)) ||
      path.startsWith(AppRoutes.leaguePickem(leagueId))) {
    return 2;
  }
  if (path.startsWith(AppRoutes.leagueTrades(leagueId))) {
    return 3;
  }
  if (path.startsWith(AppRoutes.leagueStats(leagueId)) ||
      path.startsWith(AppRoutes.leagueHeadToHead(leagueId)) ||
      path.startsWith(AppRoutes.leagueWhatIf(leagueId))) {
    return 4;
  }
  return 1;
}

/// Rahmen um alle Liga-Hauptseiten mit der Navigation durch die Bereiche.
class LeagueNavShell extends ConsumerWidget {
  const LeagueNavShell({
    required this.location,
    required this.child,
    super.key,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leagueId = leagueIdFromLocation(location);
    if (leagueId == null) {
      return child;
    }

    final destinations = leagueNavDestinations(leagueId);
    final selectedIndex = leagueNavIndexForLocation(location, leagueId);

    void onSelected(int index) => context.go(destinations[index].path);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (AppBreakpoints.isCompact(width)) {
          return Scaffold(
            body: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: _LeaguePhoneHeader(leagueId: leagueId),
                ),
                Expanded(child: child),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    label: destination.label,
                  ),
              ],
            ),
          );
        }

        final sidebar = AppBreakpoints.isExpanded(width);
        return Scaffold(
          body: Row(
            children: [
              _LeagueSideNav(
                leagueId: leagueId,
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
                extended: sidebar,
              ),
              Expanded(
                child: sidebar
                    ? child
                    : Column(
                        children: [
                          SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                              child: _LeagueSwitcher(leagueId: leagueId),
                            ),
                          ),
                          Expanded(child: child),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LeaguePhoneHeader extends ConsumerWidget {
  const _LeaguePhoneHeader({required this.leagueId});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          Expanded(child: _LeagueSwitcher(leagueId: leagueId)),
          const AccountAvatarButton(),
        ],
      ),
    );
  }
}

class _LeagueSwitcher extends ConsumerWidget {
  const _LeagueSwitcher({required this.leagueId, this.compact = false});

  final String leagueId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leagueAsync = ref.watch(leagueProvider(leagueId));
    final name = leagueAsync.maybeWhen(
      data: (league) => league.name,
      orElse: () => 'Liga',
    );

    return InkWell(
      onTap: () => context.go(AppRoutes.leagues),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.displayFont,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 22 : 28,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeagueSideNav extends StatelessWidget {
  const _LeagueSideNav({
    required this.leagueId,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
  });

  final String leagueId;
  final List<LeagueNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = extended ? 240.0 : 92.0;

    return Material(
      color: scheme.surfaceContainer,
      child: SizedBox(
        width: width,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              extended ? 16 : 8,
              20,
              extended ? 16 : 8,
              16,
            ),
            child: Column(
              children: [
                if (extended)
                  _LeagueSwitcher(leagueId: leagueId, compact: true)
                else
                  const AccountAvatarButton(),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        _SideNavItem(
                          destination: destinations[i],
                          selected: i == selectedIndex,
                          extended: extended,
                          onTap: () => onSelected(i),
                        ),
                    ],
                  ),
                ),
                if (extended) const AccountAvatarButton(showName: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final LeagueNavDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = selected
        ? (extended ? scheme.onPrimary : scheme.onPrimary)
        : scheme.onSurface;
    final background = selected ? scheme.primary : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Semantics(
            selected: selected,
            button: true,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: extended ? 14 : 4,
                vertical: extended ? 12 : 10,
              ),
              child: extended
                  ? Row(
                      children: [
                        Icon(destination.icon, size: 22, color: foreground),
                        const SizedBox(width: 14),
                        Text(
                          destination.label,
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: foreground),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Icon(destination.icon, size: 22, color: foreground),
                        const SizedBox(height: 4),
                        Text(
                          destination.label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: selected
                                    ? scheme.onPrimary
                                    : scheme.onSurfaceVariant,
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
