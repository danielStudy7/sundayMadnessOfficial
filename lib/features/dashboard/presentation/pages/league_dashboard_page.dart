import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class LeagueDashboardPage extends StatelessWidget {
  const LeagueDashboardPage({required this.leagueId, super.key});

  static const String routeName = 'league-dashboard';

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Liga-Dashboard',
      icon: Icons.dashboard_outlined,
      description:
          'Demnächst: aktuelle Saison-Tabelle und Highlights aus '
          'v_all_time_stats.',
      details: [(label: 'Liga-ID', value: leagueId)],
      appBarActions: const [AccountMenuButton()],
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.leagueStats(leagueId)),
          child: const Text('Statistiken'),
        ),
        OutlinedButton(
          onPressed: () => context.push(AppRoutes.leagueMembers(leagueId)),
          child: const Text('Mitglieder & Einladungen'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.leagueHeadToHead(leagueId)),
          child: const Text('Head-to-Head'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.leagueTrades(leagueId)),
          child: const Text('Trades'),
        ),
        TextButton(
          onPressed: () => context.go(AppRoutes.leagues),
          child: const Text('Zurück zu den Ligen'),
        ),
      ],
    );
  }
}
