import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_matchup_result.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';

abstract final class SeasonMappers {
  static LeagueSeason season(Map<String, dynamic> row) {
    return LeagueSeason(
      id: row['id'] as String,
      leagueId: row['league_id'] as String,
      year: asInt(row['year']),
      isComplete: row['is_complete'] as bool? ?? false,
      regularSeasonGames: asIntOrNull(row['regular_season_games']),
      numTeams: asIntOrNull(row['num_teams']),
      championId: row['champion_id'] as String?,
      runnerUpId: row['runner_up_id'] as String?,
      toiletBowlId: row['toilet_bowl_id'] as String?,
    );
  }

  static SeasonParticipant participant(Map<String, dynamic> row) {
    final embedded = row['managers'];
    final manager = embedded is Map ? Map<String, dynamic>.from(embedded) : null;
    return SeasonParticipant(
      id: row['id'] as String,
      seasonId: row['season_id'] as String,
      managerId: row['manager_id'] as String,
      displayName: (manager?['display_name'] as String?) ?? 'Unbekannt',
      wins: asInt(row['wins']),
      losses: asInt(row['losses']),
      ties: asInt(row['ties']),
      pointsFor: asDouble(row['points_for']),
      pointsAgainst: asDouble(row['points_against']),
      regularSeasonRank: asIntOrNull(row['regular_season_rank']),
      finalRank: asIntOrNull(row['final_rank']),
      madePlayoffs: row['made_playoffs'] as bool? ?? false,
    );
  }

  static SeasonManagerOption manager(
    Map<String, dynamic> row, {
    required bool isLeagueMember,
  }) {
    return SeasonManagerOption(
      id: row['id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      isActive: row['is_active'] as bool? ?? true,
      isLeagueMember: isLeagueMember,
    );
  }

  static SeasonMatchupResult matchup(Map<String, dynamic> row) {
    return SeasonMatchupResult(
      homeManagerId: row['home_manager_id'] as String,
      awayManagerId: row['away_manager_id'] as String,
      homePoints: asDouble(row['home_points']),
      awayPoints: asDouble(row['away_points']),
      isFinal: row['is_final'] as bool? ?? true,
      isPlayoff: row['is_playoff'] as bool? ?? false,
      isConsolation: row['is_consolation'] as bool? ?? false,
    );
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
}
