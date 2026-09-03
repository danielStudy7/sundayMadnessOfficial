import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';

import '../helpers/fake_access_gate_store.dart';
import '../helpers/fake_auth_repository.dart';

void main() {
  testWidgets('App startet mit Startseite wenn angemeldet', (tester) async {
    final fakeAuth = FakeAuthRepository(
      const AppUser(
        id: 'u1',
        email: 'dev@example.com',
        username: 'DevUser',
        emailVerified: true,
        roles: {AppRole.user},
        providerIds: ['password'],
      ),
    );
    addTearDown(fakeAuth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
          authRepositoryProvider.overrideWithValue(fakeAuth),
        ],
        child: const SundayMadnessApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Hallo,'), findsOneWidget);
    expect(find.textContaining('DevUser'), findsOneWidget);
    expect(find.text('Events & Matches'), findsOneWidget);
  });

  testWidgets('App leitet zur Anmeldung um wenn abgemeldet', (tester) async {
    final fakeAuth = FakeAuthRepository();
    addTearDown(fakeAuth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
          authRepositoryProvider.overrideWithValue(fakeAuth),
        ],
        child: const SundayMadnessApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
    expect(find.text('Mit Google fortfahren'), findsOneWidget);
  });
}
