import 'package:sunday_madness_official/features/pickem/domain/entities/cast_pickem_pick_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_standing.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/update_pickem_league_settings_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/upsert_pickem_week_config_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/repositories/pickem_repository.dart';

class FakePickemRepository implements PickemRepository {
  FakePickemRepository({
    List<PickemSeasonOption>? seasons,
    List<PickemOpenMatchup>? openMatchups,
    List<PickemWeekConfig>? weeks,
    List<PickemStanding>? standings,
    List<PickemResultRow>? results,
    PickemLeagueSettings? settings,
  })  : _seasons = seasons ??
            const [
              PickemSeasonOption(id: 'season-1', year: 2025, isComplete: false),
            ],
        _openMatchups = openMatchups ??
            [
              PickemOpenMatchup(
                matchupId: 'mu-1',
                seasonId: 'season-1',
                leagueId: '42',
                year: 2025,
                week: 1,
                homeManagerId: 'm1',
                homeName: 'Alice',
                awayManagerId: 'm2',
                awayName: 'Bob',
                hasPicked: false,
                picksOpen: true,
                isFinal: false,
                homePickCount: 4,
                awayPickCount: 2,
                pickDeadlineAt: DateTime(2025, 9, 4, 23, 59),
                closesAt: DateTime(2025, 9, 9, 9),
              ),
            ],
        _weeks = weeks ??
            [
              PickemWeekConfig(
                seasonId: 'season-1',
                week: 1,
                isClosed: false,
                hasOpenMatchups: true,
                matchupCount: 1,
                pickDeadlineAt: DateTime(2025, 9, 4, 23, 59),
                closesAt: DateTime(2025, 9, 9, 9),
              ),
            ],
        _standings = standings ??
            const [
              PickemStanding(
                seasonId: 'season-1',
                managerId: 'm1',
                displayName: 'Alice',
                picksGraded: 7,
                correct: 5,
                accuracyPct: 71.4,
              ),
              PickemStanding(
                seasonId: 'season-1',
                managerId: 'm2',
                displayName: 'Bob',
                picksGraded: 7,
                correct: 4,
                accuracyPct: 57.1,
              ),
            ],
        _results = results ??
            const [
              PickemResultRow(
                pickId: 'p1',
                matchupId: 'mu-closed',
                seasonId: 'season-1',
                week: 1,
                managerId: 'm1',
                predictedWinnerId: 'm1',
                predictedWinnerName: 'Alice',
                homeManagerId: 'm1',
                homeName: 'Alice',
                awayManagerId: 'm2',
                awayName: 'Bob',
                actualWinnerId: 'm1',
                actualWinnerName: 'Alice',
                isCorrect: true,
              ),
            ],
        _settings = settings ??
            const PickemLeagueSettings(
              leagueId: '42',
              pickDeadlineDow: 4,
              pickDeadlineHour: 23,
              pickDeadlineMinute: 59,
              closeDow: 2,
              closeHour: 9,
              closeMinute: 0,
            );

  List<PickemSeasonOption> _seasons;
  List<PickemOpenMatchup> _openMatchups;
  List<PickemWeekConfig> _weeks;
  List<PickemStanding> _standings;
  List<PickemResultRow> _results;
  PickemLeagueSettings _settings;

  CastPickemPickInput? lastPick;
  UpsertPickemWeekConfigInput? lastWeekConfig;
  UpdatePickemLeagueSettingsInput? lastLeagueSettings;
  ({String seasonId, int week})? lastClosed;

  set seasons(List<PickemSeasonOption> value) => _seasons = value;
  set openMatchups(List<PickemOpenMatchup> value) => _openMatchups = value;
  set weeks(List<PickemWeekConfig> value) => _weeks = value;
  set standings(List<PickemStanding> value) => _standings = value;
  set results(List<PickemResultRow> value) => _results = value;
  set settings(PickemLeagueSettings value) => _settings = value;

  @override
  Future<List<PickemSeasonOption>> fetchSeasons(String leagueId) async {
    return List<PickemSeasonOption>.unmodifiable(_seasons);
  }

  @override
  Future<PickemLeagueSettings> fetchLeagueSettings(String leagueId) async {
    return PickemLeagueSettings(
      leagueId: leagueId,
      pickDeadlineDow: _settings.pickDeadlineDow,
      pickDeadlineHour: _settings.pickDeadlineHour,
      pickDeadlineMinute: _settings.pickDeadlineMinute,
      closeDow: _settings.closeDow,
      closeHour: _settings.closeHour,
      closeMinute: _settings.closeMinute,
    );
  }

  @override
  Future<void> updateLeagueSettings(
    UpdatePickemLeagueSettingsInput input,
  ) async {
    lastLeagueSettings = input;
    _settings = PickemLeagueSettings(
      leagueId: input.leagueId,
      pickDeadlineDow: input.pickDeadlineDow,
      pickDeadlineHour: input.pickDeadlineHour,
      pickDeadlineMinute: input.pickDeadlineMinute,
      closeDow: input.closeDow,
      closeHour: input.closeHour,
      closeMinute: input.closeMinute,
    );
  }

  @override
  Future<List<PickemWeekConfig>> fetchWeeks(String seasonId) async {
    return List<PickemWeekConfig>.unmodifiable(
      _weeks.where((w) => w.seasonId == seasonId),
    );
  }

  @override
  Future<void> upsertWeekConfig(UpsertPickemWeekConfigInput input) async {
    lastWeekConfig = input;
    final index = _weeks.indexWhere(
      (w) => w.seasonId == input.seasonId && w.week == input.week,
    );
    final next = PickemWeekConfig(
      seasonId: input.seasonId,
      week: input.week,
      pickDeadlineAt: input.pickDeadlineAt,
      closesAt: input.closesAt,
      closedAt: index >= 0 ? _weeks[index].closedAt : null,
      isClosed: index >= 0 ? _weeks[index].isClosed : false,
      hasOpenMatchups: true,
      matchupCount: index >= 0 ? _weeks[index].matchupCount : 0,
    );
    if (index >= 0) {
      _weeks = [..._weeks]..[index] = next;
    } else {
      _weeks = [..._weeks, next];
    }
  }

  @override
  Future<void> closeSpieltag({
    required String seasonId,
    required int week,
  }) async {
    lastClosed = (seasonId: seasonId, week: week);
    final now = DateTime.now();
    _weeks = [
      for (final w in _weeks)
        if (w.seasonId == seasonId && w.week == week)
          PickemWeekConfig(
            seasonId: w.seasonId,
            week: w.week,
            pickDeadlineAt: w.pickDeadlineAt,
            closesAt: w.closesAt,
            closedAt: now,
            isClosed: true,
            hasOpenMatchups: w.hasOpenMatchups,
            matchupCount: w.matchupCount,
          )
        else
          w,
    ];
    _openMatchups = [
      for (final m in _openMatchups)
        if (m.seasonId == seasonId && m.week == week)
          PickemOpenMatchup(
            matchupId: m.matchupId,
            seasonId: m.seasonId,
            leagueId: m.leagueId,
            year: m.year,
            week: m.week,
            homeManagerId: m.homeManagerId,
            homeName: m.homeName,
            awayManagerId: m.awayManagerId,
            awayName: m.awayName,
            hasPicked: m.hasPicked,
            myPick: m.myPick,
            picksOpen: false,
            isFinal: m.isFinal,
            homePoints: m.homePoints,
            awayPoints: m.awayPoints,
            homePickCount: m.homePickCount,
            awayPickCount: m.awayPickCount,
            pickDeadlineAt: m.pickDeadlineAt,
            closesAt: m.closesAt,
            closedAt: now,
          )
        else
          m,
    ];
  }

  @override
  Future<List<PickemOpenMatchup>> fetchWeekMatchups({
    required String seasonId,
    required int week,
  }) async {
    return List<PickemOpenMatchup>.unmodifiable(
      _openMatchups.where((m) => m.seasonId == seasonId && m.week == week),
    );
  }

  @override
  Future<List<PickemOpenMatchup>> fetchOpenMatchups({
    required String leagueId,
    String? seasonId,
  }) async {
    final filtered = _openMatchups.where((m) {
      if (m.leagueId != leagueId || !m.picksOpen) {
        return false;
      }
      if (seasonId != null && m.seasonId != seasonId) {
        return false;
      }
      return true;
    }).toList();
    return List<PickemOpenMatchup>.unmodifiable(filtered);
  }

  @override
  Future<List<PickemStanding>> fetchStandings(String seasonId) async {
    return List<PickemStanding>.unmodifiable(
      _standings.where((s) => s.seasonId == seasonId),
    );
  }

  @override
  Future<List<PickemResultRow>> fetchResults({
    required String seasonId,
    required String managerId,
  }) async {
    return List<PickemResultRow>.unmodifiable(
      _results.where(
        (r) => r.seasonId == seasonId && r.managerId == managerId,
      ),
    );
  }

  @override
  Future<void> castPick(CastPickemPickInput input) async {
    lastPick = input;
    _openMatchups = [
      for (final m in _openMatchups)
        if (m.matchupId == input.matchupId)
          PickemOpenMatchup(
            matchupId: m.matchupId,
            seasonId: m.seasonId,
            leagueId: m.leagueId,
            year: m.year,
            week: m.week,
            homeManagerId: m.homeManagerId,
            homeName: m.homeName,
            awayManagerId: m.awayManagerId,
            awayName: m.awayName,
            hasPicked: true,
            myPick: input.predictedWinnerId,
            picksOpen: m.picksOpen,
            isFinal: m.isFinal,
            homePoints: m.homePoints,
            awayPoints: m.awayPoints,
            homePickCount: m.hasPicked
                ? m.homePickCount +
                    (input.predictedWinnerId == m.homeManagerId &&
                            m.myPick != m.homeManagerId
                        ? 1
                        : 0) +
                    (input.predictedWinnerId != m.homeManagerId &&
                            m.myPick == m.homeManagerId
                        ? -1
                        : 0)
                : m.homePickCount +
                    (input.predictedWinnerId == m.homeManagerId ? 1 : 0),
            awayPickCount: m.hasPicked
                ? m.awayPickCount +
                    (input.predictedWinnerId == m.awayManagerId &&
                            m.myPick != m.awayManagerId
                        ? 1
                        : 0) +
                    (input.predictedWinnerId != m.awayManagerId &&
                            m.myPick == m.awayManagerId
                        ? -1
                        : 0)
                : m.awayPickCount +
                    (input.predictedWinnerId == m.awayManagerId ? 1 : 0),
            pickDeadlineAt: m.pickDeadlineAt,
            closesAt: m.closesAt,
            closedAt: m.closedAt,
          )
        else
          m,
    ];
  }
}