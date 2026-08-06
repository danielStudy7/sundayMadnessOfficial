import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class LeaguesPage extends StatelessWidget {
  const LeaguesPage({super.key});

  static const String routePath = AppRoutes.leagues;
  static const String routeName = 'leagues';

  /// Demo-Liga, damit die Liga-Routen vor dem Datenlayer navigierbar sind.
  static const String _demoLeagueId = 'demo';

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Ligen',
      icon: Icons.sports_football_outlined,
      description: 'Demnächst: deine Ligen, Einladungen und Rollen.',
      actions: [
        FilledButton(
          onPressed: () =>
              context.go(AppRoutes.leagueDashboard(_demoLeagueId)),
          child: const Text('Demo-Liga öffnen'),
        ),
      ],
    );
  }
}
