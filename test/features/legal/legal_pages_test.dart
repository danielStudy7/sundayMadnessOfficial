import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/constants/legal_info.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';
import 'package:sunday_madness_official/features/legal/presentation/providers/legal_providers.dart';

import '../../helpers/fake_access_gate_store.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_data_export_repository.dart';

const _signedInUser = AppUser(
  id: 'u1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  AppUser? user,
  DataExportRepository? dataExport,
}) async {
  final fakeAuth = FakeAuthRepository(user);
  addTearDown(fakeAuth.dispose);

  final container = ProviderContainer(
    overrides: [
      accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
      authRepositoryProvider.overrideWithValue(fakeAuth),
      if (dataExport != null)
        dataExportRepositoryProvider.overrideWithValue(dataExport),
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
  testWidgets('Rechtstexte sind ohne Anmeldung erreichbar', (tester) async {
    final container = await _pumpApp(tester);
    final router = container.read(goRouterProvider);

    for (final route in [
      AppRoutes.privacy,
      AppRoutes.licenses,
    ]) {
      router.go(route);
      await tester.pumpAndSettle();

      expect(
        router.state.uri.path,
        route,
        reason: '$route darf nicht auf den Login umgeleitet werden',
      );
    }
  });

  testWidgets('Datenschutzerklärung nennt Verantwortlichen und Kontakt', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    container.read(goRouterProvider).go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(find.textContaining(LegalInfo.providerName), findsWidgets);
    expect(find.textContaining(LegalInfo.email), findsWidgets);
  });

  testWidgets('Datenschutzerklärung nennt Rechte und Auftragsverarbeiter', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    container.read(goRouterProvider).go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Datenschutzerklärung'), findsOneWidget);
    expect(find.textContaining('Supabase'), findsWidgets);
    expect(find.textContaining('Auskunft'), findsWidgets);
    expect(find.textContaining('Aufsichtsbehörde'), findsWidgets);
  });

  testWidgets('Zurück aus einem Rechtstext führt nicht ins Leere', (
    tester,
  ) async {
    final container = await _pumpApp(tester, user: _signedInUser);
    final router = container.read(goRouterProvider);

    router.go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.home);
  });

  testWidgets('Datenexport braucht eine Session', (tester) async {
    final container = await _pumpApp(tester);
    container.read(goRouterProvider).go(AppRoutes.dataExport);
    await tester.pumpAndSettle();

    expect(container.read(goRouterProvider).state.uri.path, AppRoutes.login);
  });

  testWidgets('Datenexport kopiert das JSON in die Zwischenablage', (
    tester,
  ) async {
    final fakeExport = FakeDataExportRepository();
    String? copied;

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final container = await _pumpApp(
      tester,
      user: _signedInUser,
      dataExport: fakeExport,
    );
    container.read(goRouterProvider).go(AppRoutes.dataExport);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'In Zwischenablage'));
    await tester.pumpAndSettle();

    expect(fakeExport.callCount, 1);
    expect(copied, contains('export_version'));
    expect(
      find.text('Datenexport in die Zwischenablage kopiert.'),
      findsOneWidget,
    );
  });

  testWidgets('Fehlgeschlagener Datenexport zeigt eine Meldung', (
    tester,
  ) async {
    final container = await _pumpApp(
      tester,
      user: _signedInUser,
      dataExport: FakeDataExportRepository(
        failure: const DataExportFailure('unknown'),
      ),
    );
    container.read(goRouterProvider).go(AppRoutes.dataExport);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'In Zwischenablage'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Export ist fehlgeschlagen'), findsOneWidget);
  });
}
