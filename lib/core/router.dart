import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/widgets/not_found_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/login_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/register_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/pages/league_dashboard_page.dart';
import 'package:sunday_madness_official/features/feed/presentation/pages/feed_page.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/pages/head_to_head_page.dart';
import 'package:sunday_madness_official/features/home/presentation/pages/landing_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/create_league_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/join_league_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/league_members_page.dart';
import 'package:sunday_madness_official/features/leagues/presentation/pages/leagues_page.dart';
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

abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  static const leagues = '/leagues';
  static const createLeague = '/leagues/new';
  static const joinLeague = '/leagues/join';

  static const leagueFeedPattern = '/league/:id/feed';
  static const leagueDashboardPattern = '/league/:id/dashboard';
  static const leagueMembersPattern = '/league/:id/members';
  static const leagueSeasonsPattern = '/league/:id/seasons';
  static const leagueSeasonDetailPattern = '/league/:id/seasons/:seasonId';
  static const leagueStatsPattern = '/league/:id/stats';
  static const leagueHeadToHeadPattern = '/league/:id/h2h';
  static const leagueMatchupsPattern = '/league/:id/matchups';
  static const leagueMatchupDetailPattern = '/league/:id/matchups/:matchupId';
  static const leaguePickemPattern = '/league/:id/pickem';
  static const leagueWhatIfPattern = '/league/:id/what-if';
  static const leagueTradesPattern = '/league/:id/trades';
  static const leagueTradeTribunalPattern = '/league/:id/trades/:tradeId';
  static const managerPattern = '/manager/:id';

  /// Query-Parameter, unter dem [joinLeague] einen Einladungstoken erwartet.
  static const invitationTokenParam = 'token';

  static String joinLeagueWithToken(String token) =>
      Uri(path: joinLeague, queryParameters: {invitationTokenParam: token})
          .toString();

  static String leagueFeed(String leagueId) => '/league/$leagueId/feed';
  static String leagueDashboard(String leagueId) => '/league/$leagueId/dashboard';
  static String leagueMembers(String leagueId) => '/league/$leagueId/members';
  static String leagueSeasons(String leagueId) => '/league/$leagueId/seasons';
  static String leagueSeason(String leagueId, String seasonId) =>
      '/league/$leagueId/seasons/$seasonId';
  static String leagueStats(String leagueId) => '/league/$leagueId/stats';
  static String leagueHeadToHead(String leagueId) => '/league/$leagueId/h2h';
  static String leagueMatchups(String leagueId) => '/league/$leagueId/matchups';
  static String leagueMatchup(String leagueId, String matchupId) =>
      '/league/$leagueId/matchups/$matchupId';
  static String leaguePickem(String leagueId) => '/league/$leagueId/pickem';
  static String leagueWhatIf(String leagueId) => '/league/$leagueId/what-if';
  static String leagueTrades(String leagueId) => '/league/$leagueId/trades';
  static String leagueTradeTribunal(String leagueId, String tradeId) =>
      '/league/$leagueId/trades/$tradeId';
  static String manager(String managerId) => '/manager/$managerId';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final refresh = _GoRouterRefreshStream(authRepository.authStateChanges());

  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = authRepository.currentUser;
      final location = state.matchedLocation;

      final isAuthRoute = location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword;

      if (user == null && !isAuthRoute) {
        return AppRoutes.login;
      }

      if (user != null && isAuthRoute) {
        return AppRoutes.leagues;
      }

      return null;
    },
    routes: [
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
      GoRoute(
        path: AppRoutes.leagueFeedPattern,
        name: FeedPage.routeName,
        builder: (context, state) => FeedPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueDashboardPattern,
        name: LeagueDashboardPage.routeName,
        builder: (context, state) => LeagueDashboardPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueMembersPattern,
        name: LeagueMembersPage.routeName,
        builder: (context, state) => LeagueMembersPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueSeasonDetailPattern,
        name: SeasonDetailPage.routeName,
        builder: (context, state) => SeasonDetailPage(
          leagueId: state.pathParameters['id']!,
          seasonId: state.pathParameters['seasonId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueSeasonsPattern,
        name: LeagueSeasonsPage.routeName,
        builder: (context, state) => LeagueSeasonsPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueStatsPattern,
        name: LeagueStatsPage.routeName,
        builder: (context, state) => LeagueStatsPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueHeadToHeadPattern,
        name: HeadToHeadPage.routeName,
        builder: (context, state) => HeadToHeadPage(
          leagueId: state.pathParameters['id']!,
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
        path: AppRoutes.leagueMatchupsPattern,
        name: MatchupsPage.routeName,
        builder: (context, state) => MatchupsPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leaguePickemPattern,
        name: PickemPage.routeName,
        builder: (context, state) => PickemPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.leagueWhatIfPattern,
        name: WhatIfPage.routeName,
        builder: (context, state) => WhatIfPage(
          leagueId: state.pathParameters['id']!,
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
      GoRoute(
        path: AppRoutes.leagueTradesPattern,
        name: TradesPage.routeName,
        builder: (context, state) => TradesPage(
          leagueId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.managerPattern,
        name: ManagerProfilePage.routeName,
        builder: (context, state) => ManagerProfilePage(
          managerId: state.pathParameters['id']!,
        ),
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

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
