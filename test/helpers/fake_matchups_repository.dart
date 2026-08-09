import 'package:sunday_madness_official/features/matchups/domain/entities/cast_matchup_pick_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/create_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/finalize_matchup_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pick_summary.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_rivalry_snapshot.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/update_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/repositories/matchups_repository.dart';

/// Test-Double für Spieltage ohne Netzwerkkontakt.
class FakeMatchupsRepository implements MatchupsRepository {
  FakeMatchupsRepository({
    this.seasons = const [
      MatchupSeasonOption(id: 'season-1', year: 2025, isComplete: false),
    ],
    this.weeks = const [1],
    this.matchups = const [
      SpieltagMatchup(
        id: 'matchup-1',
        seasonId: 'season-1',
        leagueId: '42',
        week: 1,
        homeManagerId: 'm1',
        homeName: 'Alice',
        awayManagerId: 'm2',
        awayName: 'Bob',
        homePoints: 0,
        awayPoints: 0,
        isFinal: false,
        isPlayoff: false,
        isConsolation: false,
      ),
    ],
    this.managers = const [
      MatchupManagerOption(id: 'm1', displayName: 'Alice'),
      MatchupManagerOption(id: 'm2', displayName: 'Bob'),
    ],
    this.pickSummary = const MatchupPickSummary(
      homePickCount: 0,
      awayPickCount: 0,
    ),
    this.rivalry,
  });

  final List<MatchupSeasonOption> seasons;
  final List<int> weeks;
  final List<SpieltagMatchup> matchups;
  final List<MatchupManagerOption> managers;
  final MatchupPickSummary pickSummary;
  final MatchupRivalrySnapshot? rivalry;

  CreateSpieltagInput? lastCreate;
  UpdateSpieltagInput? lastUpdate;
  FinalizeMatchupInput? lastFinalize;
  CastMatchupPickInput? lastPick;

  @override
  Future<List<MatchupSeasonOption>> fetchSeasons(String leagueId) async =>
      seasons;

  @override
  Future<List<int>> fetchWeeks(String seasonId) async => weeks;

  @override
  Future<List<SpieltagMatchup>> fetchMatchupsForWeek({
    required String seasonId,
    required int week,
  }) async {
    return [
      for (final matchup in matchups)
        if (matchup.seasonId == seasonId && matchup.week == week) matchup,
    ];
  }

  @override
  Future<SpieltagMatchup> fetchMatchup(String matchupId) async {
    return matchups.firstWhere((m) => m.id == matchupId);
  }

  @override
  Future<List<MatchupManagerOption>> fetchSeasonManagers(
    String seasonId,
  ) async =>
      managers;

  @override
  Future<void> createSpieltag(CreateSpieltagInput input) async {
    lastCreate = input;
  }

  @override
  Future<void> updateSpieltag(UpdateSpieltagInput input) async {
    lastUpdate = input;
  }

  @override
  Future<void> finalizeMatchup(FinalizeMatchupInput input) async {
    lastFinalize = input;
  }

  @override
  Future<void> deleteMatchup(String matchupId) async {}

  @override
  Future<void> deleteSpieltag({
    required String seasonId,
    required int week,
  }) async {}

  @override
  Future<MatchupPickSummary> fetchPickSummary({
    required String matchupId,
    required String homeManagerId,
    required String awayManagerId,
    String? currentManagerId,
  }) async =>
      pickSummary;

  @override
  Future<void> castPick(CastMatchupPickInput input) async {
    lastPick = input;
  }

  @override
  Future<MatchupRivalrySnapshot?> fetchRivalrySnapshot({
    required String matchupId,
    required String leagueId,
    required String homeManagerId,
    required String awayManagerId,
  }) async =>
      rivalry;
}
