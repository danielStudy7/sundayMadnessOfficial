import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class TradesPage extends StatelessWidget {
  const TradesPage({required this.leagueId, super.key});

  static const String routeName = 'league-trades';

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Trades',
      icon: Icons.swap_horiz_outlined,
      description:
          'Demnächst: Trade-Historie mit Bewertung aus v_trade_evaluation.',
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
