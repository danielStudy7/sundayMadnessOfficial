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
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/what_if/presentation/providers/what_if_providers.dart';

import '../../helpers/fake_access_gate_store.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_dashboard_repository.dart';
import '../../helpers/fake_feed_repository.dart';
import '../../helpers/fake_head_to_head_repository.dart';
import '../../helpers/fake_leagues_repository.dart';
import '../../helpers/fake_matchups_repository.dart';
import '../../helpers/fake_pickem_repository.dart';
import '../../helpers/fake_seasons_repository.dart';
import '../../helpers/fake_trade_tribunal_repository.dart';
import '../../helpers/fake_what_if_repository.dart';

const _signedInUser = AppUser(
  id: 'user-1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

/// Startet die App mit einer Liga, in der [role] gilt, und liefert deren ID.
Future<({ProviderContainer container, String leagueId})> _pumpLeague(
  WidgetTester tester, {
  required Size size,
  MemberRole role = MemberRole.member,
}) async {
  final fakeAuth = FakeAuthRepository(_signedInUser);
  addTearDown(fakeAuth.dispose);

  final fakeLeagues = FakeLeaguesRepository();
  final league = fakeLeagues.seedLeague(name: 'Sunday Madness', role: role);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
      authRepositoryProvider.overrideWithValue(fakeAuth),
      leaguesRepositoryProvider.overrideWithValue(fakeLeagues),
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
  container.read(goRouterProvider).go(AppRoutes.leagueFeed(league.id));
  await tester.pumpAndSettle();

  return (container: container, leagueId: league.id);
}

void main() {
  testWidgets('Schmale Fenster tragen die Liga-Navigation als Leiste unten', (
    tester,
  ) async {
    await _pumpLeague(tester, size: const Size(420, 900));

    expect(find.byType(NavigationRail), findsNothing);

    final scaffold = tester.widget<Scaffold>(
      find
          .ancestor(
            of: find.text('Feed'),
            matching: find.byType(Scaffold),
          )
          .last,
    );
    expect(scaffold.bottomNavigationBar, isNotNull);
  });

  testWidgets('Ein Tipp auf einen Bereich wechselt die Route', (tester) async {
    final app = await _pumpLeague(tester, size: const Size(420, 900));
    final router = app.container.read(goRouterProvider);

    // Statistiken liegt außerhalb des sichtbaren Ausschnitts der Leiste.
    await tester.ensureVisible(find.text('Statistiken'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistiken'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.leagueStats(app.leagueId));
    expect(find.widgetWithText(AppBar, 'Statistiken'), findsOneWidget);
  });

  testWidgets('Breite Fenster bekommen eine NavigationRail', (tester) async {
    await _pumpLeague(tester, size: const Size(1000, 900));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      0,
    );
  });

  testWidgets('Mitglieder sehen die Saison-Verwaltung nicht', (tester) async {
    await _pumpLeague(tester, size: const Size(1000, 900));

    expect(find.text('Saisons'), findsNothing);
  });

  testWidgets('Owner sehen die Saison-Verwaltung', (tester) async {
    await _pumpLeague(
      tester,
      size: const Size(1000, 900),
      role: MemberRole.owner,
    );

    expect(find.text('Saisons'), findsOneWidget);
  });

  testWidgets('Sehr schmale Fenster laufen nicht über', (tester) async {
    await _pumpLeague(
      tester,
      size: const Size(320, 640),
      role: MemberRole.owner,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Die Rail scrollt in flachen Fenstern statt überzulaufen', (
    tester,
  ) async {
    await _pumpLeague(
      tester,
      size: const Size(1000, 300),
      role: MemberRole.owner,
    );

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Saisons'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Detailseiten tragen keine Liga-Navigation', (tester) async {
    final app = await _pumpLeague(tester, size: const Size(1000, 900));

    app.container
        .read(goRouterProvider)
        .go(AppRoutes.leagueMatchup(app.leagueId, 'matchup-1'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Wochentipps'), findsNothing);
  });
}
