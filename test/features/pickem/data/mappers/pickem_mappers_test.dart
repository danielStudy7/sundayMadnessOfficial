import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/pickem/data/mappers/pickem_exception_mapper.dart';
import 'package:sunday_madness_official/features/pickem/data/mappers/pickem_mappers.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_deadline_suggestions.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('PickemMappers', () {
    test('openMatchup mapped from week board row', () {
      final matchup = PickemMappers.openMatchup({
        'matchup_id': 'mu-1',
        'season_id': 's1',
        'league_id': 'l1',
        'year': 2025,
        'week': 3,
        'home_manager_id': 'm1',
        'home_name': 'Alice',
        'away_manager_id': 'm2',
        'away_name': 'Bob',
        'has_picked': true,
        'my_pick': 'm1',
        'picks_open': true,
        'is_final': false,
        'home_points': 0,
        'away_points': 0,
        'home_pick_count': 7,
        'away_pick_count': 3,
        'pick_deadline_at': '2025-09-04T21:59:00.000Z',
      });

      expect(matchup.matchupId, 'mu-1');
      expect(matchup.week, 3);
      expect(matchup.hasPicked, isTrue);
      expect(matchup.picksOpen, isTrue);
      expect(matchup.pickedHome, isTrue);
      expect(matchup.homeShare, closeTo(0.7, 0.001));
      expect(matchup.homeOdds, closeTo(1 / 0.7, 0.01));
      expect(matchup.awayOdds, closeTo(1 / 0.3, 0.01));
      expect(matchup.pickDeadlineAt, isNotNull);
    });

    test('leagueSettings mapped with defaults', () {
      final settings = PickemMappers.leagueSettings({
        'pickem_pick_deadline_dow': 4,
        'pickem_pick_deadline_time': '23:59:00',
        'pickem_close_dow': 2,
        'pickem_close_time': '09:00:00',
      }, leagueId: 'l1');

      expect(settings.pickDeadlineDow, 4);
      expect(settings.pickDeadlineHour, 23);
      expect(settings.pickDeadlineMinute, 59);
      expect(settings.closeDow, 2);
      expect(settings.closeHour, 9);
    });

    test('standing mapped with accuracy', () {
      final standing = PickemMappers.standing({
        'season_id': 's1',
        'manager_id': 'm1',
        'display_name': 'Alice',
        'picks_graded': 10,
        'correct': 7,
        'accuracy_pct': 70.0,
      });

      expect(standing.correct, 7);
      expect(standing.picksGraded, 10);
      expect(standing.accuracyPct, 70.0);
    });

    test('result maps a missed pick as not submitted', () {
      final row = PickemMappers.result(
        row: {
          'pick_id': null,
          'matchup_id': 'mu-1',
          'season_id': 's1',
          'week': 1,
          'manager_id': 'm3',
          'predicted_winner_id': null,
          'actual_winner_id': 'm1',
          'is_correct': false,
        },
        managerNames: const {'m1': 'Alice', 'm2': 'Bob'},
        matchups: const {
          'mu-1': (
            homeId: 'm1',
            homeName: 'Alice',
            awayId: 'm2',
            awayName: 'Bob',
          ),
        },
      );

      expect(row.hasPick, isFalse);
      expect(row.isCorrect, isFalse);
      expect(row.actualWinnerName, 'Alice');
      expect(row.predictedWinnerName, isNull);
    });
  });

  group('PickemDeadlineSuggestions', () {
    test('suggests next Thursday 23:59 after a Monday', () {
      final settings = const PickemLeagueSettings(
        leagueId: 'l1',
        pickDeadlineDow: 4,
        pickDeadlineHour: 23,
        pickDeadlineMinute: 59,
        closeDow: 2,
        closeHour: 9,
        closeMinute: 0,
      );
      // Monday 2025-09-01
      final pick = PickemDeadlineSuggestions.suggestPickDeadline(
        settings,
        from: DateTime(2025, 9, 1, 10),
      );
      expect(pick.weekday, DateTime.thursday);
      expect(pick.hour, 23);
      expect(pick.minute, 59);

      final close = PickemDeadlineSuggestions.suggestCloseAt(
        settings,
        after: pick,
      );
      expect(close.weekday, DateTime.tuesday);
      expect(close.hour, 9);
      expect(close.isAfter(pick), isTrue);
    });
  });

  group('PickemExceptionMapper', () {
    test('maps RLS / closed matchup to PickemClosedFailure', () {
      final failure = PickemExceptionMapper.map(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );
      expect(failure, isA<PickemClosedFailure>());
    });
  });
}
