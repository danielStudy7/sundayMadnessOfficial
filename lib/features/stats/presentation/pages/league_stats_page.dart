import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class LeagueStatsPage extends StatelessWidget {
  const LeagueStatsPage({required this.leagueId, super.key});

  static const String routeName = 'league-stats';

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Statistiken',
      icon: Icons.leaderboard_outlined,
      description:
          'Demnächst: GOAT-Ranking, Luck Index, Toilet Bowl und Rivalitäten.',
      details: [(label: 'Liga-ID', value: leagueId)],
      appBarActions: const [AccountMenuButton()],
      actions: [
        TextButton(
          onPressed: () => context.go(AppRoutes.leagueDashboard(leagueId)),
          child: const Text('Zurück zum Dashboard'),
        ),
      ],
    );
  }
}
