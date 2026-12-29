/// Pfade und Query-Parameter der App.
///
/// Liegt getrennt von `router.dart`, damit auch Data-Schichten die Pfade
/// lesen können, ohne den kompletten Router mit allen Seiten zu ziehen.
/// `router.dart` reexportiert diese Datei, bestehende Importe bleiben gültig.
abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const privacy = '/datenschutz';
  static const licenses = '/lizenzen';

  /// Codewall: ohne gültigen Einladungscode kommt niemand in die App.
  static const codewall = '/zugang';

  /// Selbstauskunft nach Art. 15/20 DSGVO — nur mit Session sinnvoll.
  static const dataExport = '/meine-daten';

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

  /// Query-Parameter, in dem [login] das ursprünglich angefragte Ziel merkt.
  static const redirectParam = 'redirect';

  static String joinLeagueWithToken(String token) => Uri(
    path: joinLeague,
    queryParameters: {invitationTokenParam: token},
  ).toString();

  static String loginWithRedirect(String target) =>
      Uri(path: login, queryParameters: {redirectParam: target}).toString();

  static String codewallWithRedirect(String target) =>
      Uri(path: codewall, queryParameters: {redirectParam: target}).toString();

  static String registerWithRedirect(String? target) =>
      target == null || target.isEmpty
      ? register
      : Uri(
          path: register,
          queryParameters: {redirectParam: target},
        ).toString();

  static String leagueFeed(String leagueId) => '/league/$leagueId/feed';
  static String leagueDashboard(String leagueId) =>
      '/league/$leagueId/dashboard';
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
  static String leaguePickemEvaluation(String leagueId) => Uri(
    path: leaguePickem(leagueId),
    queryParameters: const {'tab': 'auswertung'},
  ).toString();
  static String leagueWhatIf(String leagueId) => '/league/$leagueId/what-if';
  static String leagueTrades(String leagueId) => '/league/$leagueId/trades';
  static String leagueTradeTribunal(String leagueId, String tradeId) =>
      '/league/$leagueId/trades/$tradeId';
  static String manager(String managerId) => '/manager/$managerId';
}
