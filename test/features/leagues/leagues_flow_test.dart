import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_role.dart';
import 'package:sunday_madness_official/features/auth/domain/entities/app_user.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/league_members_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';

import '../../helpers/fake_access_gate_store.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_leagues_repository.dart';

const _signedInUser = AppUser(
  id: 'user-1',
  email: 'dev@example.com',
  username: 'DevUser',
  emailVerified: true,
  roles: {AppRole.user},
  providerIds: ['password'],
);

Future<ProviderContainer> _pumpLeagues(
  WidgetTester tester,
  FakeLeaguesRepository fakeLeagues,
) async {
  final fakeAuth = FakeAuthRepository(_signedInUser);
  addTearDown(fakeAuth.dispose);

  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      accessGateStoreProvider.overrideWithValue(FakeAccessGateStore()),
      authRepositoryProvider.overrideWithValue(fakeAuth),
      leaguesRepositoryProvider.overrideWithValue(fakeLeagues),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SundayMadnessApp(),
    ),
  );
  container.read(goRouterProvider).go(AppRoutes.leagues);
  await tester.pumpAndSettle();

  return container;
}

void main() {
  testWidgets('Ohne Ligen erscheint der Empty-State', (tester) async {
    await _pumpLeagues(tester, FakeLeaguesRepository(managerId: null));

    expect(find.text('Noch keine Liga'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Liga erstellen'),
      findsWidgets,
    );
  });

  testWidgets('Liga erstellen macht den Ersteller zum Owner', (tester) async {
    final fakeLeagues = FakeLeaguesRepository(managerId: null);
    await _pumpLeagues(tester, fakeLeagues);

    await tester.tap(find.widgetWithText(FilledButton, 'Liga erstellen').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Sunday Madness');
    await tester.tap(find.widgetWithText(FilledButton, 'Liga erstellen'));
    await tester.pumpAndSettle();

    // Nach dem Anlegen landet der Owner direkt auf dem Mitglieder-Screen.
    expect(find.text('Mitglieder'), findsWidgets);
    expect(find.text('Sunday Madness'), findsWidgets);
    expect(find.text('Owner'), findsOneWidget);
    expect(fakeLeagues.leagues.single.name, 'Sunday Madness');
    expect(fakeLeagues.members.single.role, MemberRole.owner);
  });

  testWidgets('Owner erstellt eine Einladung und bekommt den Token angezeigt',
      (tester) async {
    final fakeLeagues = FakeLeaguesRepository();
    final league = fakeLeagues.seedLeague(name: 'Sunday Madness');
    final container = await _pumpLeagues(tester, fakeLeagues);

    container.read(goRouterProvider).push(AppRoutes.leagueMembers(league.id));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Einladen'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Erstellen'));
    await tester.pumpAndSettle();

    final invitation = fakeLeagues.invitations.single;
    expect(invitation.role, MemberRole.member);
    expect(find.text(invitation.token), findsOneWidget);
  });

  testWidgets('Mitglieder sehen keine Einladungen', (tester) async {
    final fakeLeagues = FakeLeaguesRepository();
    final league = fakeLeagues.seedLeague(
      name: 'Sunday Madness',
      role: MemberRole.member,
    );
    final container = await _pumpLeagues(tester, fakeLeagues);

    container.read(goRouterProvider).push(AppRoutes.leagueMembers(league.id));
    await tester.pumpAndSettle();

    // Die Liga-Navigation trägt ebenfalls ein „Mitglieder“ — hier ist die
    // Überschrift auf der Seite gemeint.
    expect(
      find.descendant(
        of: find.byType(LeagueMembersPage),
        matching: find.text('Mitglieder'),
      ),
      findsWidgets,
    );
    expect(find.text('Einladungen'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Einladen'), findsNothing);
  });

  testWidgets('Zweiter User löst die Einladung ein und ist danach Mitglied',
      (tester) async {
    final fakeLeagues = FakeLeaguesRepository(managerId: 'manager-1');
    final league = fakeLeagues.seedLeague(name: 'Sunday Madness');
    final invitation = await fakeLeagues.createInvitation(
      leagueId: league.id,
      role: MemberRole.member,
    );

    // Ab hier ist ein anderer User eingeloggt, der noch kein Mitglied ist.
    fakeLeagues.managerId = 'manager-2';

    final container = await _pumpLeagues(tester, fakeLeagues);
    expect(find.text('Noch keine Liga'), findsOneWidget);

    container.read(goRouterProvider).push(AppRoutes.joinLeague);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, invitation.token);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Einladung prüfen'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday Madness'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Liga beitreten'));
    await tester.pumpAndSettle();

    expect(
      fakeLeagues.members.where((member) => member.managerId == 'manager-2'),
      hasLength(1),
    );
    expect(fakeLeagues.invitations.single.status, InviteStatus.accepted);

    container.read(goRouterProvider).go(AppRoutes.leagues);
    await tester.pumpAndSettle();

    expect(find.text('Sunday Madness'), findsWidgets);
    expect(find.text('Mitglied'), findsOneWidget);
  });

  testWidgets('Abgelaufene Einladung lässt sich nicht einlösen', (tester) async {
    final fakeLeagues = FakeLeaguesRepository(managerId: 'manager-1');
    final league = fakeLeagues.seedLeague(name: 'Sunday Madness');
    fakeLeagues.invitations.add(
      LeagueInvitation(
        id: 'invitation-expired',
        leagueId: league.id,
        token: 'ffffffffffffffffffffffffffffffff',
        role: MemberRole.member,
        status: InviteStatus.pending,
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
    fakeLeagues.managerId = 'manager-2';

    final container = await _pumpLeagues(tester, fakeLeagues);
    container.read(goRouterProvider).push(AppRoutes.joinLeague);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'ffffffffffffffffffffffffffffffff',
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Einladung prüfen'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Liga beitreten'), findsNothing);
    expect(find.textContaining('nicht mehr gültig'), findsOneWidget);
  });

  testWidgets('Der letzte Owner kann sich nicht selbst degradieren',
      (tester) async {
    final fakeLeagues = FakeLeaguesRepository();
    final league = fakeLeagues.seedLeague(name: 'Sunday Madness');
    final container = await _pumpLeagues(tester, fakeLeagues);

    container.read(goRouterProvider).push(AppRoutes.leagueMembers(league.id));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mitglied verwalten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rolle: Mitglied'));
    await tester.pumpAndSettle();

    expect(find.textContaining('mindestens einen Owner'), findsOneWidget);
    expect(fakeLeagues.members.single.role, MemberRole.owner);
  });
}
