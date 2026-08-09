import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_manager.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_schedule_row.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_season_option.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/domain/repositories/what_if_repository.dart';

class FakeWhatIfRepository implements WhatIfRepository {
  FakeWhatIfRepository({
    List<WhatIfSeasonOption>? seasons,
    List<WhatIfManager>? managers,
    bool hasFinalMatchups = true,
    WhatIfSummary? summary,
    List<WhatIfScheduleRow>? schedule,
  })  : _seasons = seasons ??
            const [
              WhatIfSeasonOption(id: 'season-1', year: 2025, isComplete: false),
            ],
        _managers = managers ??
            const [
              WhatIfManager(id: 'm1', displayName: 'Alice'),
              WhatIfManager(id: 'm2', displayName: 'Bob'),
              WhatIfManager(id: 'm3', displayName: 'Carol'),
            ],
        _hasFinalMatchups = hasFinalMatchups,
        _summary = summary ??
            const WhatIfSummary(
              seasonId: 'season-1',
              managerId: 'm1',
              actualWins: 6,
              actualLosses: 7,
              actualTies: 0,
              bestCaseWins: 9,
              worstCaseWins: 4,
              avgWinsAllSchedules: 7.5,
              winsVsAverage: 1.5,
            ),
        _schedule = schedule ??
            const [
              WhatIfScheduleRow(
                seasonId: 'season-1',
                managerId: 'm1',
                scheduleOf: 'm1',
                scheduleOfName: 'Alice',
                games: 13,
                wins: 6,
                losses: 7,
                ties: 0,
                winPct: 0.462,
                isActual: true,
              ),
              WhatIfScheduleRow(
                seasonId: 'season-1',
                managerId: 'm1',
                scheduleOf: 'm2',
                scheduleOfName: 'Bob',
                games: 12,
                wins: 9,
                losses: 3,
                ties: 0,
                winPct: 0.75,
              ),
              WhatIfScheduleRow(
                seasonId: 'season-1',
                managerId: 'm1',
                scheduleOf: 'm3',
                scheduleOfName: 'Carol',
                games: 12,
                wins: 4,
                losses: 8,
                ties: 0,
                winPct: 0.333,
              ),
            ];

  List<WhatIfSeasonOption> _seasons;
  List<WhatIfManager> _managers;
  bool _hasFinalMatchups;
  WhatIfSummary? _summary;
  List<WhatIfScheduleRow> _schedule;

  set seasons(List<WhatIfSeasonOption> value) => _seasons = value;
  set managers(List<WhatIfManager> value) => _managers = value;
  set hasFinal(bool value) => _hasFinalMatchups = value;
  set summary(WhatIfSummary? value) => _summary = value;
  set schedule(List<WhatIfScheduleRow> value) => _schedule = value;

  @override
  Future<List<WhatIfSeasonOption>> fetchSeasons(String leagueId) async {
    return List.unmodifiable(_seasons);
  }

  @override
  Future<List<WhatIfManager>> fetchManagers(String seasonId) async {
    return List.unmodifiable(_managers);
  }

  @override
  Future<bool> hasFinalMatchups(String seasonId) async {
    return _hasFinalMatchups;
  }

  @override
  Future<WhatIfSummary?> fetchSummary({
    required String seasonId,
    required String managerId,
  }) async {
    final summary = _summary;
    if (summary == null) {
      return null;
    }
    if (summary.seasonId != seasonId || summary.managerId != managerId) {
      return null;
    }
    return summary;
  }

  @override
  Future<List<WhatIfScheduleRow>> fetchScheduleMatrix({
    required String seasonId,
    required String managerId,
  }) async {
    return List.unmodifiable([
      for (final row in _schedule)
        if (row.seasonId == seasonId && row.managerId == managerId) row,
    ]);
  }
}
