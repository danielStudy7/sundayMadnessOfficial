import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/providers/feed_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';
import 'package:sunday_madness_official/features/what_if/presentation/providers/what_if_providers.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';

import '../helpers/fake_access_gate_store.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_dashboard_repository.dart';
import '../helpers/fake_feed_repository.dart';
import '../helpers/fake_head_to_head_repository.dart';
import '../helpers/fake_leagues_repository.dart';
import '../helpers/fake_matchups_repository.dart';
import '../helpers/fake_pickem_repository.dart';
import '../helpers/fake_seasons_repository.dart';
import '../helpers/fake_trade_tribunal_repository.dart';
import '../helpers/fake_what_if_repository.dart';

const _signedInUser = AppUser(
  id: 'u1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

Future<GoRouterHarness> _pumpApp(WidgetTester tester) async {
  final fakeAuth = FakeAuthRepository(_signedInUser);
  addTearDown(fakeAuth.dispose);

  final container = ProviderContainer(
    overrides: [
      accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
      authRepositoryProvider.overrideWithValue(fakeAuth),
      leaguesRepositoryProvider.overrideWithValue(FakeLeaguesRepository()),
      dashboardRepositoryProvider.overrideWithValue(FakeDashboardRepository()),
      feedRepositoryProvider.overrideWithValue(FakeFeedRepository()),
      tradeTribunalRepositoryProvider.overrideWithValue(
        FakeTradeTribunalRepository(),
      ),
      matchupsRepositoryProvider.overrideWithValue(FakeMatchupsRepository()),
      seasonsRepositoryProvider.overrideWithValue(FakeSeasonsRepository()),
      pickemRepositoryProvider.overrideWithValue(FakePickemRepository()),
      whatIfRepositoryProvider.overrideWithValue(FakeWhatIfRepository()),
      headToHeadRepositoryProvider.overrideWithValue(
        FakeHeadToHeadRepository(),
      ),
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

  return GoRouterHarness(container);
}

class GoRouterHarness {
  GoRouterHarness(this.container);

  final ProviderContainer container;

  Future<void> go(WidgetTester tester, String location) async {
    container.read(goRouterProvider).go(location);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('Platzhalter-Routen sind angemeldet erreichbar', (tester) async {
    final harness = await _pumpApp(tester);

    await harness.go(tester, AppRoutes.leagues);
    expect(find.widgetWithText(AppBar, 'Ligen'), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueFeed('42'));
    expect(find.text(FeedMessages.emptyTitle), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueDashboard('42'));
    expect(find.widgetWithText(AppBar, 'Liga-Dashboard'), findsOneWidget);
    expect(find.text('Regular Season All-Time Statistik'), findsOneWidget);
    expect(find.text('Alice'), findsWidgets);

    await harness.go(tester, AppRoutes.leagueSeasons('42'));
    expect(find.widgetWithText(AppBar, SeasonMessages.title), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueSeason('42', 'season-1'));
    expect(
      find.widgetWithText(AppBar, SeasonMessages.detailTitle),
      findsOneWidget,
    );

    await harness.go(tester, AppRoutes.leagueStats('42'));
    expect(find.widgetWithText(AppBar, 'Statistiken'), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueHeadToHead('42'));
    expect(find.widgetWithText(AppBar, 'Head-to-Head'), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueMatchups('42'));
    expect(find.widgetWithText(AppBar, MatchupMessages.title), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueMatchup('42', 'matchup-1'));
    expect(find.widgetWithText(AppBar, 'Matchup'), findsOneWidget);

    await harness.go(tester, AppRoutes.leaguePickem('42'));
    expect(find.widgetWithText(AppBar, PickemMessages.title), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueWhatIf('42'));
    expect(find.widgetWithText(AppBar, WhatIfMessages.title), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueTrades('42'));
    expect(find.widgetWithText(AppBar, 'Trades'), findsOneWidget);

    await harness.go(tester, AppRoutes.leagueTradeTribunal('42', 'trade-1'));
    expect(
      find.widgetWithText(AppBar, TradeMessages.tribunalTitle),
      findsOneWidget,
    );

    await harness.go(tester, AppRoutes.manager('7'));
    expect(find.widgetWithText(AppBar, 'Manager-Profil'), findsOneWidget);
  });

  testWidgets('Startseite navigiert zu den Ligen', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Zu meinen Ligen'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Ligen'), findsOneWidget);
  });

  testWidgets('Liga-Routen sind ohne Anmeldung geschützt', (tester) async {
    final fakeAuth = FakeAuthRepository();
    addTearDown(fakeAuth.dispose);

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

    container.read(goRouterProvider).go(AppRoutes.leagues);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
  });

  testWidgets(
    'Einladungslink überlebt den Login-Umweg und landet danach beim Beitritt',
    (tester) async {
      final fakeAuth = FakeAuthRepository();
      addTearDown(fakeAuth.dispose);

      final container = ProviderContainer(
        overrides: [
          accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
          authRepositoryProvider.overrideWithValue(fakeAuth),
          leaguesRepositoryProvider.overrideWithValue(FakeLeaguesRepository()),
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

      final router = container.read(goRouterProvider);
      final invitation = AppRoutes.joinLeagueWithToken('abc123');
      router.go(invitation);
      await tester.pumpAndSettle();

      // Ohne Session landet der Aufruf beim Login, der Einladungslink hängt
      // aber als Redirect-Ziel in der Adresse.
      expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
      expect(
        router.state.uri.queryParameters[AppRoutes.redirectParam],
        invitation,
      );

      fakeAuth.setUser(_signedInUser);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.joinLeague);
      expect(
        router.state.uri.queryParameters[AppRoutes.invitationTokenParam],
        'abc123',
      );
    },
  );

  testWidgets('Reset-Passwort-Route ist ohne Session erreichbar', (
    tester,
  ) async {
    final fakeAuth = FakeAuthRepository();
    addTearDown(fakeAuth.dispose);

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

    final router = container.read(goRouterProvider);
    router.go(AppRoutes.resetPassword);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.resetPassword);
    // Ohne gültigen Recovery-Link fehlt die Session — dann statt Formular der
    // Weg zu einem neuen Link.
    expect(
      find.widgetWithText(FilledButton, 'Neuen Link anfordern'),
      findsOneWidget,
    );
  });
}
