import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/app_routes.dart';
import 'package:sunday_madness_official/core/widgets/not_found_page.dart';
import 'package:sunday_madness_official/features/access/presentation/pages/codewall_page.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/login_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/register_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/reset_password_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/pages/league_dashboard_page.dart';
import 'package:sunday_madness_official/features/feed/presentation/pages/feed_page.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/pages/head_to_head_page.dart';
import 'package:sunday_madness_official/features/home/presentation/pages/landing_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/create_league_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/join_league_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/league_members_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/leagues_page.dart';
import 'package:sunday_madness_official/features/legal/presentation/pages/data_export_page.dart';
import 'package:sunday_madness_official/features/legal/presentation/pages/licenses_page.dart';
import 'package:sunday_madness_official/features/legal/presentation/pages/privacy_policy_page.dart';
import 'package:sunday_madness_official/features/manager/presentation/pages/manager_profile_page.dart';
import 'package:sunday_madness_official/features/matchups/presentation/pages/matchup_detail_page.dart';
import 'package:sunday_madness_official/features/matchups/presentation/pages/matchups_page.dart';
import 'package:sunday_madness_official/features/pickem/presentation/pages/pickem_page.dart';
import 'package:sunday_madness_official/features/seasons/presentation/pages/league_seasons_page.dart';
import 'package:sunday_madness_official/features/seasons/presentation/pages/season_detail_page.dart';
import 'package:sunday_madness_official/features/stats/presentation/pages/league_stats_page.dart';
import 'package:sunday_madness_official/features/trades/presentation/pages/trade_tribunal_page.dart';
import 'package:sunday_madness_official/features/trades/presentation/pages/trades_page.dart';
import 'package:sunday_madness_official/features/what_if/presentation/pages/what_if_page.dart';
import 'package:sunday_madness_official/shared/widgets/league_nav_shell.dart';

export 'package:sunday_madness_official/core/app_routes.dart';

/// Routen, die unabhängig von Codewall und Anmeldestatus erreichbar bleiben.
///
/// Der Passwort-Link muss auch auf einem fremden Gerät funktionieren, auf dem
/// die Codewall noch nicht geöffnet wurde — sonst käme niemand mehr an sein
/// Konto, der sein Passwort vergessen hat.
const _publicRoutes = {
  AppRoutes.resetPassword,
  AppRoutes.privacy,
  AppRoutes.licenses,
};

/// Prüft ein Redirect-Ziel aus der Query, bevor der Router dorthin springt.
///
/// Erlaubt sind nur app-interne Pfade. `//host` und `https://host` würden vom
/// Browser als externe Adresse gelesen — darüber ließe sich ein Login-Link
/// bauen, der am Ende auf einer fremden Seite landet.
/// Routen, die nur ohne Session sinnvoll sind.
bool _isAuthRoute(String path) =>
    path == AppRoutes.login ||
    path == AppRoutes.register ||
    path == AppRoutes.forgotPassword;

String? _safeRedirectTarget(String? target) {
  if (target == null || target.isEmpty) {
    return null;
  }
  if (!target.startsWith('/') || target.startsWith('//')) {
    return null;
  }
  return target;
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final refresh = _GoRouterRefreshStream(authRepository.authStateChanges());

  ref.onDispose(refresh.dispose);

  // Der Router darf beim Öffnen der Codewall nicht neu gebaut werden — das
  // würde die Navigationshistorie verwerfen. Also nur neu bewerten.
  ref.listen(accessGateProvider, (_, _) => refresh.notify());

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = authRepository.currentUser;
      final location = state.matchedLocation;

      // Datenschutzerklärung, Lizenzen und der Link aus der Passwort-Mail
      // müssen in jedem Zustand erreichbar sein — ohne Session, weil sie
      // öffentlich sind, und mit Session, weil man sie aus der App aufruft.
      if (_publicRoutes.contains(location)) {
        return null;
      }

      // Die Codewall steht vor allem anderen, auch vor dem Login: Fremde
      // sollen die App nicht einmal zu Gesicht bekommen.
      final gate = ref.read(accessGateProvider);
      if (!gate.isUnlocked) {
        if (location == AppRoutes.codewall) {
          return null;
        }
        final target = state.uri.toString();
        return target == AppRoutes.home
            ? AppRoutes.codewall
            : AppRoutes.codewallWithRedirect(target);
      }

      // Beim Verlassen der Codewall wird die Anmeldung direkt für das Ziel
      // geprüft. Der Umweg über die Startseite wäre die Kette
      // /zugang → / → /login — und darin steckt die Startseite doppelt, was
      // GoRouter als Redirect-Zyklus abbricht.
      if (location == AppRoutes.codewall) {
        final target =
            _safeRedirectTarget(
              state.uri.queryParameters[AppRoutes.redirectParam],
            ) ??
            AppRoutes.home;

        if (user == null && !_isAuthRoute(Uri.parse(target).path)) {
          return target == AppRoutes.home
              ? AppRoutes.login
              : AppRoutes.loginWithRedirect(target);
        }
        return target;
      }

      final isAuthRoute = _isAuthRoute(location);

      if (user == null && !isAuthRoute) {
        // Das angefragte Ziel im Login-Link mitschleppen, sonst geht z. B.
        // der Einladungstoken aus /leagues/join?token=… verloren.
        final target = state.uri.toString();
        return target == AppRoutes.home
            ? AppRoutes.login
            : AppRoutes.loginWithRedirect(target);
      }

      if (user != null && isAuthRoute) {
        return _safeRedirectTarget(
              state.uri.queryParameters[AppRoutes.redirectParam],
            ) ??
            AppRoutes.leagues;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.codewall,
        name: CodewallPage.routeName,
        builder: (context, state) => const CodewallPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: LandingPage.routeName,
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: LoginPage.routeName,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: RegisterPage.routeName,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: ForgotPasswordPage.routeName,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: ResetPasswordPage.routeName,
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        name: PrivacyPolicyPage.routeName,
        builder: (context, state) => const PrivacyPolicyPage(),
      ),
      GoRoute(
        path: AppRoutes.licenses,
        name: LicensesPage.routeName,
        builder: (context, state) => const LicensesPage(),
      ),
      GoRoute(
        path: AppRoutes.dataExport,
        name: DataExportPage.routeName,
        builder: (context, state) => const DataExportPage(),
      ),
      GoRoute(
        path: AppRoutes.leagues,
        name: LeaguesPage.routeName,
        builder: (context, state) => const LeaguesPage(),
      ),
      GoRoute(
        path: AppRoutes.createLeague,
        name: CreateLeaguePage.routeName,
        builder: (context, state) => const CreateLeaguePage(),
      ),
      GoRoute(
        path: AppRoutes.joinLeague,
        name: JoinLeaguePage.routeName,
        builder: (context, state) => JoinLeaguePage(
          token: state.uri.queryParameters[AppRoutes.invitationTokenParam],
        ),
      ),
      // Detailseiten stehen bewusst vor der ShellRoute: `/seasons/:seasonId`
      // muss vor `/seasons` geprüft werden. Sie tragen keine Liga-Navigation,
      // dort ist der Zurück-Weg der richtige.
      GoRoute(
        path: AppRoutes.leagueSeasonDetailPattern,
        name: SeasonDetailPage.routeName,
        builder: (context, state) => SeasonDetailPage(
          leagueId: state.pathParameters['id']!,
          seasonId: state.pathParameters['seasonId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueMatchupDetailPattern,
        name: MatchupDetailPage.routeName,
        builder: (context, state) => MatchupDetailPage(
          leagueId: state.pathParameters['id']!,
          matchupId: state.pathParameters['matchupId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueTradeTribunalPattern,
        name: TradeTribunalPage.routeName,
        builder: (context, state) => TradeTribunalPage(
          leagueId: state.pathParameters['id']!,
          tradeId: state.pathParameters['tradeId']!,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            LeagueNavShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.leagueFeedPattern,
            name: FeedPage.routeName,
            builder: (context, state) =>
                FeedPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueDashboardPattern,
            name: LeagueDashboardPage.routeName,
            builder: (context, state) =>
                LeagueDashboardPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueMembersPattern,
            name: LeagueMembersPage.routeName,
            builder: (context, state) =>
                LeagueMembersPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueSeasonsPattern,
            name: LeagueSeasonsPage.routeName,
            builder: (context, state) =>
                LeagueSeasonsPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueStatsPattern,
            name: LeagueStatsPage.routeName,
            builder: (context, state) =>
                LeagueStatsPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueHeadToHeadPattern,
            name: HeadToHeadPage.routeName,
            builder: (context, state) =>
                HeadToHeadPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueMatchupsPattern,
            name: MatchupsPage.routeName,
            builder: (context, state) =>
                MatchupsPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leaguePickemPattern,
            name: PickemPage.routeName,
            builder: (context, state) => PickemPage(
              leagueId: state.pathParameters['id']!,
              initialTab: state.uri.queryParameters['tab'] == 'auswertung'
                  ? 1
                  : 0,
            ),
          ),
          GoRoute(
            path: AppRoutes.leagueWhatIfPattern,
            name: WhatIfPage.routeName,
            builder: (context, state) =>
                WhatIfPage(leagueId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.leagueTradesPattern,
            name: TradesPage.routeName,
            builder: (context, state) =>
                TradesPage(leagueId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.managerPattern,
        name: ManagerProfilePage.routeName,
        builder: (context, state) =>
            ManagerProfilePage(managerId: state.pathParameters['id']!),
      ),
    ],
    errorBuilder: (context, state) => NotFoundPage(uri: state.uri.toString()),
  );
});

/// Notifies [GoRouter] when auth state changes.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  /// Lässt den Router seine Redirects neu bewerten, ohne dass der Stream
  /// etwas geliefert hat.
  void notify() => notifyListeners();

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
