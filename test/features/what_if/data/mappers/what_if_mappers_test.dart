import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/what_if/data/mappers/what_if_exception_mapper.dart';
import 'package:sunday_madness_official/features/what_if/data/mappers/what_if_mappers.dart';
import 'package:sunday_madness_official/features/what_if/domain/entities/what_if_summary.dart';
import 'package:sunday_madness_official/features/what_if/domain/failures/what_if_failure.dart';
import 'package:sunday_madness_official/features/what_if/presentation/utils/what_if_messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('WhatIfMappers', () {
    test('summary mapped from view row', () {
      final summary = WhatIfMappers.summary({
        'season_id': 's1',
        'manager_id': 'm1',
        'actual_wins': 6,
        'actual_losses': 7,
        'actual_ties': 0,
        'best_case_wins': 9,
        'worst_case_wins': 4,
        'avg_wins_all_schedules': 7.5,
        'wins_vs_average': 1.5,
      });

      expect(summary.actualWins, 6);
      expect(summary.bestCaseWins, 9);
      expect(summary.avgWinsAllSchedules, 7.5);
      expect(summary.avgWinsRounded, 8);
      expect(summary.avgLossesRounded, 5);
    });

    test('schedule row mapped with name', () {
      final row = WhatIfMappers.scheduleRow(
        row: {
          'season_id': 's1',
          'manager_id': 'm1',
          'schedule_of': 'm2',
          'games': 12,
          'wins': 9,
          'losses': 3,
          'ties': 0,
          'win_pct': 0.75,
        },
        scheduleOfName: 'Bob',
      );

      expect(row.scheduleOf, 'm2');
      expect(row.scheduleOfName, 'Bob');
      expect(row.recordLabel, '9-3');
      expect(row.isActual, isFalse);
    });

    test('actualRow builds highlighted own schedule', () {
      const summary = WhatIfSummary(
        seasonId: 's1',
        managerId: 'm1',
        actualWins: 6,
        actualLosses: 7,
        actualTies: 0,
        bestCaseWins: 9,
        worstCaseWins: 4,
        avgWinsAllSchedules: 7.5,
      );
      final row = WhatIfMappers.actualRow(
        summary: summary,
        managerName: 'Alice',
      );

      expect(row.isActual, isTrue);
      expect(row.scheduleOf, 'm1');
      expect(row.wins, 6);
      expect(row.recordLabel, '6-7');
    });
  });

  group('WhatIfMessages', () {
    test('narrative uses rounded average record', () {
      const summary = WhatIfSummary(
        seasonId: 's1',
        managerId: 'm1',
        actualWins: 6,
        actualLosses: 7,
        actualTies: 0,
        bestCaseWins: 9,
        worstCaseWins: 4,
        avgWinsAllSchedules: 7.5,
      );

      expect(
        WhatIfMessages.narrative(summary),
        'Mit einem durchschnittlichen Spielplan hättest du '
        '8-5 statt 6-7 gestanden.',
      );
    });
  });

  group('WhatIfExceptionMapper', () {
    test('maps auth and network', () {
      expect(
        WhatIfExceptionMapper.map(const AuthException('jwt expired')),
        isA<WhatIfNotAuthenticatedFailure>(),
      );
      expect(
        WhatIfExceptionMapper.map(Exception('SocketException: timeout')),
        isA<WhatIfNetworkFailure>(),
      );
    });
  });
}
