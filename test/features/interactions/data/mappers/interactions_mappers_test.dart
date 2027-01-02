import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/interactions/data/mappers/interactions_exception_mapper.dart';
import 'package:sunday_madness_official/features/interactions/data/mappers/interactions_mappers.dart';
import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';
import 'package:sunday_madness_official/features/interactions/presentation/utils/interactions_messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('InteractionsMappers', () {
    test('fromBannerRow maps upcoming duel fields', () {
      final info = InteractionsMappers.fromBannerRow({
        'manager_id': 'm1',
        'opponent_id': 'm2',
        'opponent_name': 'Bob',
        'h2h_games': 6,
        'h2h_wins': 4,
        'h2h_losses': 2,
        'h2h_ties': 0,
        'avg_pf': 112.4,
        'avg_pa': 98.1,
        'last_meeting_week': 9,
        'last_meeting_year': 2025,
        'last_pf': 112.4,
        'last_pa': 98.1,
        'week': 3,
      }, opponentAvatarUrl: 'https://example.com/a.png');

      expect(info.isUpcomingDuel, isTrue);
      expect(info.upcomingWeek, 3);
      expect(info.opponentName, 'Bob');
      expect(info.opponentAvatarUrl, 'https://example.com/a.png');
      expect(info.wins, 4);
      expect(info.losses, 2);
      expect(info.hasLastMeeting, isTrue);
    });

    test('fromRivalFallback maps without upcoming week', () {
      final info = InteractionsMappers.fromRivalFallback(
        managerId: 'm1',
        opponentId: 'm2',
        opponentName: 'Bob',
        h2hRow: {
          'games': 10,
          'wins': 3,
          'losses': 7,
          'ties': 0,
          'avg_pf': 100.0,
          'avg_pa': 110.5,
        },
        lastMeetingWeek: 12,
        lastMeetingYear: 2024,
        lastPf: 95.2,
        lastPa: 101.0,
      );

      expect(info.isUpcomingDuel, isFalse);
      expect(info.upcomingWeek, isNull);
      expect(info.games, 10);
      expect(info.avgPa, 110.5);
    });

    test('liest numeric-Punkte auch als String', () {
      expect(InteractionsMappers.asDoubleOrNull('112.34'), 112.34);
      expect(InteractionsMappers.asDoubleOrNull(98), 98);
    });

    test('fact maps rpc row', () {
      final fact = InteractionsMappers.fact({
        'category': 'blowout',
        'fact': 'Bob gewann mit 40 Punkten Vorsprung.',
        'manager_id': 'm2',
        'year': 2023,
      });

      expect(fact.category, 'blowout');
      expect(fact.fact, contains('Bob'));
      expect(fact.year, 2023);
    });
  });

  group('InteractionsMessages', () {
    test('recordLabel prefers dich when leading', () {
      expect(
        InteractionsMessages.recordLabel(
          wins: 4,
          losses: 2,
          opponentName: 'Bob',
        ),
        '4-2 für dich',
      );
    });

    test('recordLabel names opponent when trailing', () {
      expect(
        InteractionsMessages.recordLabel(
          wins: 2,
          losses: 4,
          opponentName: 'Bob',
        ),
        '4-2 für Bob',
      );
    });

    test('formats points with German comma', () {
      expect(InteractionsMessages.formatPts(112.4), '112,40');
      expect(
        InteractionsMessages.lastMeetingLine(
          year: 2025,
          week: 9,
          pf: 112.4,
          pa: 98.1,
        ),
        'zuletzt 2025, Woche 9: 112,40 : 98,10',
      );
    });
  });

  group('InteractionsExceptionMapper', () {
    test('maps permission postgrest code', () {
      final failure = InteractionsExceptionMapper.map(
        const PostgrestException(message: 'denied', code: '42501'),
      );
      expect(failure, isA<InteractionsPermissionFailure>());
    });
  });
}
