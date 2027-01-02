import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/shared/widgets/fact_of_the_day.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_dashboard_repository.dart';
import '../../helpers/fake_interactions_repository.dart';

const _signedInUser = AppUser(
  id: 'u1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

void main() {
  testWidgets(
    'zeigt bei Ladefehler einen Dashboard-Fakt statt Netzwerkfehler',
    (tester) async {
      final interactions = FakeInteractionsRepository(throwOnFact: true);
      final fakeAuth = FakeAuthRepository(_signedInUser);
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            interactionsRepositoryProvider.overrideWithValue(interactions),
            dashboardRepositoryProvider.overrideWithValue(
              FakeDashboardRepository(),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: FactOfTheDay(leagueId: '42')),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('Netzwerkfehler'), findsNothing);
      expect(find.textContaining('Alice'), findsOneWidget);
      expect(find.text('Fakt des Tages'), findsOneWidget);
    },
  );

  testWidgets('zeigt den geladenen Funfact an', (tester) async {
    final interactions = FakeInteractionsRepository(
      fact: const DailyLeagueFact(
        category: 'weekly_high',
        fact: 'Bob hält den Wochenrekord.',
        managerId: 'm2',
      ),
    );
    final fakeAuth = FakeAuthRepository(_signedInUser);
    addTearDown(fakeAuth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          interactionsRepositoryProvider.overrideWithValue(interactions),
          dashboardRepositoryProvider.overrideWithValue(
            FakeDashboardRepository(),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: FactOfTheDay(leagueId: '42')),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('Bob hält den Wochenrekord.'), findsOneWidget);
  });
}
