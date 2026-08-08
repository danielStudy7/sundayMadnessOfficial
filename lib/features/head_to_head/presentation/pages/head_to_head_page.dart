import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class HeadToHeadPage extends StatelessWidget {
  const HeadToHeadPage({required this.leagueId, super.key});

  static const String routeName = 'league-head-to-head';

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Head-to-Head',
      icon: Icons.compare_arrows_outlined,
      description:
          'Demnächst: Manager A gegen Manager B auf Basis von v_head_to_head.',
      details: [(label: 'Liga-ID', value: leagueId)],
      appBarActions: const [AccountMenuButton()],
      actions: [
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.manager('demo')),
          child: const Text('Beispiel-Manager öffnen'),
        ),
        TextButton(
          onPressed: () => context.go(AppRoutes.leagueDashboard(leagueId)),
          child: const Text('Zurück zum Dashboard'),
        ),
      ],
    );
  }
}
