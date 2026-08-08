import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/shared/widgets/placeholder_page.dart';

class ManagerProfilePage extends StatelessWidget {
  const ManagerProfilePage({required this.managerId, super.key});

  static const String routeName = 'manager-profile';

  final String managerId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Manager-Profil',
      icon: Icons.person_outline,
      description:
          'Demnächst: Trophy Room, All-Time-Stats und Karriere-Chart.',
      details: [(label: 'Manager-ID', value: managerId)],
      appBarActions: const [AccountMenuButton()],
      actions: [
        TextButton(
          onPressed: () => context.go(AppRoutes.leagues),
          child: const Text('Zurück zu den Ligen'),
        ),
      ],
    );
  }
}
