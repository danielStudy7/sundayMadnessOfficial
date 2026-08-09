import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';

abstract final class MatchupMappers {
  static MatchupSeasonOption season(Map<String, dynamic> row) {
    return MatchupSeasonOption(
      id: row['id'] as String,
      year: asInt(row['year']),
      isComplete: row['is_complete'] as bool? ?? false,
    );
  }

  static MatchupManagerOption manager(Map<String, dynamic> row) {
    final embedded = row['managers'];
    final map = embedded is Map ? Map<String, dynamic>.from(embedded) : null;
    return MatchupManagerOption(
      id: (map?['id'] as String?) ?? row['manager_id'] as String,
      displayName: (map?['display_name'] as String?) ?? 'Unbekannt',
    );
  }

  static SpieltagMatchup matchup(Map<String, dynamic> row) {
    final home = _embeddedManager(row['home_manager']);
    final away = _embeddedManager(row['away_manager']);
    final season = row['seasons'];
    final seasonMap =
        season is Map ? Map<String, dynamic>.from(season) : null;

    return SpieltagMatchup(
      id: row['id'] as String,
      seasonId: row['season_id'] as String,
      leagueId: (seasonMap?['league_id'] as String?) ??
          (row['league_id'] as String? ?? ''),
      week: asInt(row['week']),
      homeManagerId: row['home_manager_id'] as String,
      homeName: (home?['display_name'] as String?) ?? 'Unbekannt',
      awayManagerId: row['away_manager_id'] as String,
      awayName: (away?['display_name'] as String?) ?? 'Unbekannt',
      homePoints: asDouble(row['home_points']),
      awayPoints: asDouble(row['away_points']),
      isFinal: row['is_final'] as bool? ?? true,
      isPlayoff: row['is_playoff'] as bool? ?? false,
      isConsolation: row['is_consolation'] as bool? ?? false,
    );
  }

  static MatchupPickSummary pickSummary({
    required List<Map<String, dynamic>> pickRows,
    required String homeManagerId,
    required String awayManagerId,
    String? currentManagerId,
  }) {
    var home = 0;
    var away = 0;
    String? myPick;
    for (final row in pickRows) {
      final winner = row['predicted_winner_id'] as String?;
      final managerId = row['manager_id'] as String?;
      if (winner == homeManagerId) {
        home++;
      } else if (winner == awayManagerId) {
        away++;
      }
      if (currentManagerId != null && managerId == currentManagerId) {
        myPick = winner;
      }
    }
    return MatchupPickSummary(
      homePickCount: home,
      awayPickCount: away,
      myPredictedWinnerId: myPick,
    );
  }

  static MatchupRivalrySnapshot rivalryFromBanner(
    Map<String, dynamic> homePerspective,
  ) {
    return MatchupRivalrySnapshot(
      games: asInt(homePerspective['h2h_games']),
      homeWins: asInt(homePerspective['h2h_wins']),
      awayWins: asInt(homePerspective['h2h_losses']),
      ties: asInt(homePerspective['h2h_ties']),
      avgPfHome: asDoubleOrNull(homePerspective['avg_pf']),
      avgPaHome: asDoubleOrNull(homePerspective['avg_pa']),
      lastMeetingWeek: asIntOrNull(homePerspective['last_meeting_week']),
      lastMeetingYear: asIntOrNull(homePerspective['last_meeting_year']),
      lastHomePoints: asDoubleOrNull(homePerspective['last_pf']),
      lastAwayPoints: asDoubleOrNull(homePerspective['last_pa']),
    );
  }

  static MatchupRivalrySnapshot rivalryFromH2h(Map<String, dynamic> row) {
    return MatchupRivalrySnapshot(
      games: asInt(row['games']),
      homeWins: asInt(row['wins']),
      awayWins: asInt(row['losses']),
      ties: asInt(row['ties']),
      avgPfHome: asDoubleOrNull(row['avg_pf']),
      avgPaHome: asDoubleOrNull(row['avg_pa']),
    );
  }

  static Map<String, dynamic>? _embeddedManager(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static int? asIntOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  static double asDouble(Object? value) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }

  static double? asDoubleOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }
}
