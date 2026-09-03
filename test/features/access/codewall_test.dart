import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/constants/access_code.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/domain/services/access_code_verifier.dart';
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

/// Ein Code, dessen Abdruck zum Test-Digest passt. Der echte Code steht
/// nirgends im Repository, deshalb prüfen die Tests gegen einen eigenen.
const _testCode = 'GEHEIM12-GEHEIM34';

final _testDigest = AccessCodeDigest(
  salt: base64Encode(List.filled(16, 7)),
  hash: base64Encode(
    AccessCodeVerifier.derive(
      AccessCodeVerifier.normalize(_testCode),
      AccessCodeDigest(
        salt: base64Encode(List.filled(16, 7)),
        hash: '',
        iterations: 1000,
      ),
    ),
  ),
  iterations: 1000,
);

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  bool unlocked = false,
  AppUser? user,
  FakeAccessGateStore? store,
}) async {
  final fakeAuth = FakeAuthRepository(user);
  addTearDown(fakeAuth.dispose);

  final container = ProviderContainer(
    overrides: [
      accessCodeDigestProvider.overrideWithValue(_testDigest),
      accessGateStoreProvider.overrideWithValue(
        store ??
            FakeAccessGateStore(
              unlocked: unlocked,
              digestHash: _testDigest.hash,
            ),
      ),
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
  group('AccessCodeVerifier', () {
    test('akzeptiert den passenden Code', () {
      expect(AccessCodeVerifier.matches(_testCode, _testDigest), isTrue);
    });

    test('ignoriert Trennstriche und Leerzeichen', () {
      expect(
        AccessCodeVerifier.matches('  GEHEIM12 GEHEIM34 ', _testDigest),
        isTrue,
      );
      expect(
        AccessCodeVerifier.matches('GEHEIM12GEHEIM34', _testDigest),
        isTrue,
      );
    });

    test('unterscheidet Groß- und Kleinschreibung', () {
      expect(
        AccessCodeVerifier.matches('geheim12-geheim34', _testDigest),
        isFalse,
      );
    });

    test('weist falsche und leere Eingaben ab', () {
      expect(AccessCodeVerifier.matches('GEHEIM12-GEHEIM35', _testDigest),
          isFalse);
      expect(AccessCodeVerifier.matches('', _testDigest), isFalse);
      expect(AccessCodeVerifier.matches('   ', _testDigest), isFalse);
    });

    test('die zerlegte Ableitung liefert dasselbe wie die durchgehende',
        () async {
      final chunked = await AccessCodeVerifier.deriveAsync(
        AccessCodeVerifier.normalize(_testCode),
        _testDigest,
      );
      final direct = AccessCodeVerifier.derive(
        AccessCodeVerifier.normalize(_testCode),
        _testDigest,
      );

      expect(chunked, direct);
      expect(AccessCodeVerifier.matchesDigest(chunked, _testDigest), isTrue);
    });

    test('der Fortschritt endet bei 1 und läuft nicht zurück', () async {
      final reported = <double>[];
      await AccessCodeVerifier.deriveAsync(
        AccessCodeVerifier.normalize(_testCode),
        // Genug Runden, dass mindestens eine Zeitscheibe gemeldet wird.
        AccessCodeDigest(
          salt: _testDigest.salt,
          hash: _testDigest.hash,
          iterations: 200000,
        ),
        onProgress: reported.add,
      );

      expect(reported.last, 1);
      expect(reported, everyElement(inInclusiveRange(0, 1)));
      for (var i = 1; i < reported.length; i++) {
        expect(reported[i], greaterThanOrEqualTo(reported[i - 1]));
      }
    });

    test('der hinterlegte Abdruck ist kein Klartext-Code', () {
      // Sicherung gegen ein versehentliches Zurückfallen auf den Klartext.
      final decoded = base64Decode(AccessCode.digest.hash);
      expect(decoded.length, 32);
      expect(AccessCode.digest.iterations, greaterThanOrEqualTo(100000));
    });
  });

  group('Codewall', () {
    testWidgets('ohne Code führt jede Route auf die Codewall', (tester) async {
      final container = await _pumpApp(tester);
      final router = container.read(goRouterProvider);

      expect(router.state.uri.path, AppRoutes.codewall);
      expect(find.text('Zugang freischalten'), findsOneWidget);

      router.go(AppRoutes.leagues);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.codewall);
    });

    testWidgets('die Codewall steht auch vor dem Login', (tester) async {
      final container = await _pumpApp(tester);

      container.read(goRouterProvider).go(AppRoutes.login);
      await tester.pumpAndSettle();

      expect(find.text('Zugang freischalten'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Anmelden'), findsNothing);
    });

    testWidgets('Datenschutz und Passwort-Reset bleiben offen', (tester) async {
      final container = await _pumpApp(tester);
      final router = container.read(goRouterProvider);

      for (final route in [
        AppRoutes.privacy,
        AppRoutes.licenses,
        AppRoutes.resetPassword,
      ]) {
        router.go(route);
        await tester.pumpAndSettle();

        expect(
          router.state.uri.path,
          route,
          reason: '$route muss auch vor der Codewall erreichbar sein',
        );
      }
    });

    testWidgets('ein falscher Code öffnet nichts', (tester) async {
      final container = await _pumpApp(tester);

      await tester.enterText(find.byType(TextFormField), 'falsch-falsch');
      await tester.tap(find.text('Zugang freischalten'));
      await tester.pumpAndSettle();

      expect(find.text('Dieser Code passt nicht.'), findsOneWidget);
      expect(
        container.read(goRouterProvider).state.uri.path,
        AppRoutes.codewall,
      );
    });

    testWidgets('der richtige Code öffnet die App und wird gemerkt', (
      tester,
    ) async {
      final store = FakeAccessGateStore(
        unlocked: false,
        digestHash: _testDigest.hash,
      );
      final container = await _pumpApp(tester, store: store);

      await tester.enterText(find.byType(TextFormField), _testCode);
      await tester.tap(find.text('Zugang freischalten'));
      await tester.pumpAndSettle();

      // Ohne Session endet der Weg beim Login — die Codewall ist damit durch.
      expect(container.read(goRouterProvider).state.uri.path, AppRoutes.login);
      expect(find.text('Zugang freischalten'), findsNothing);

      // Gemerkt wird der Abdruck, nie der Code selbst.
      expect(store.written, _testDigest.hash);
      expect(store.written, isNot(contains(_testCode)));
    });

    testWidgets('mit gemerktem Code startet die App direkt', (tester) async {
      final container = await _pumpApp(
        tester,
        unlocked: true,
        user: _signedInUser,
      );

      expect(container.read(goRouterProvider).state.uri.path, AppRoutes.home);
      expect(find.text('Zugang freischalten'), findsNothing);
    });

    testWidgets('das ursprüngliche Ziel überlebt die Codewall', (tester) async {
      final container = await _pumpApp(tester);
      final router = container.read(goRouterProvider);

      final invitation = AppRoutes.joinLeagueWithToken('abc123');
      router.go(invitation);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.codewall);
      expect(
        router.state.uri.queryParameters[AppRoutes.redirectParam],
        invitation,
      );
    });
  });
}
