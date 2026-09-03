import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';

import '../../helpers/fake_access_gate_store.dart';
import '../../helpers/fake_auth_repository.dart';

const _signedInUser = AppUser(
  id: 'u1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  FakeAuthRepository fakeAuth,
) async {
  addTearDown(fakeAuth.dispose);

  // Die Auth-Formulare sind höher als der Standard-Testviewport (800x600).
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
      authRepositoryProvider.overrideWithValue(fakeAuth),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SundayMadnessApp(),
    ),
  );
  await tester.pumpAndSettle();

  return container;
}

void main() {
  testWidgets('Login leitet zu den Ligen weiter', (tester) async {
    await _pumpApp(tester, FakeAuthRepository());

    expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'dev@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'geheim1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Anmelden'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Ligen'), findsOneWidget);
  });

  testWidgets('Registrierung übergibt den Anzeigenamen und landet bei den Ligen',
      (tester) async {
    final fakeAuth = FakeAuthRepository();
    final container = await _pumpApp(tester, fakeAuth);

    container.read(goRouterProvider).go(AppRoutes.register);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'DevUser');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'dev@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'geheim1234');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Konto erstellen'));
    await tester.pumpAndSettle();

    expect(fakeAuth.lastRegisteredUsername, 'DevUser');
    expect(find.widgetWithText(AppBar, 'Ligen'), findsOneWidget);
  });

  testWidgets('Abmelden aus den Ligen führt zurück zur Anmeldung',
      (tester) async {
    final container = await _pumpApp(tester, FakeAuthRepository(_signedInUser));

    container.read(goRouterProvider).go(AppRoutes.leagues);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Konto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abmelden'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
  });

  testWidgets('Angemeldete Nutzer werden von /login weggeleitet',
      (tester) async {
    final container = await _pumpApp(tester, FakeAuthRepository(_signedInUser));

    container.read(goRouterProvider).go(AppRoutes.login);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Ligen'), findsOneWidget);
  });
}
