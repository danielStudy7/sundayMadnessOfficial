import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/head_to_head/data/mappers/head_to_head_mappers.dart';

void main() {
  group('HeadToHeadMappers.managers', () {
    test('dedupliziert und sortiert nach Anzeigenamen', () {
      final managers = HeadToHeadMappers.managers([
        {'id': 'm2', 'display_name': 'Bob'},
        {'id': 'm1', 'display_name': 'Alice'},
        {'id': 'm2', 'display_name': 'Bob Dup'},
      ]);

      expect(managers, hasLength(2));
      expect(managers[0].id, 'm1');
      expect(managers[0].displayName, 'Alice');
      expect(managers[1].id, 'm2');
      expect(managers[1].displayName, 'Bob');
    });

    test('ersetzt fehlende Namen durch Unbekannt', () {
      final managers = HeadToHeadMappers.managers([
        {'id': 'm1', 'display_name': null},
      ]);

      expect(managers.single.displayName, 'Unbekannt');
    });
  });

  group('HeadToHeadMappers.record', () {
    test('mappt View-Row auf Domain-Entity', () {
      final record = HeadToHeadMappers.record(
        {
          'manager_id': 'm1',
          'opponent_id': 'm2',
          'games': 10,
          'wins': 6,
          'losses': 3,
          'ties': 1,
          'avg_pf': 112.5,
          'avg_pa': 98.25,
          'biggest_win_margin': 42.0,
        },
        managerId: 'm1',
        opponentId: 'm2',
        managerName: 'Alice',
        opponentName: 'Bob',
      );

      expect(record, isNotNull);
      expect(record!.managerName, 'Alice');
      expect(record.opponentName, 'Bob');
      expect(record.games, 10);
      expect(record.wins, 6);
      expect(record.losses, 3);
      expect(record.ties, 1);
      expect(record.avgPf, 112.5);
      expect(record.avgPa, 98.25);
      expect(record.biggestWinMargin, 42.0);
      expect(record.biggestWinWinnerId, 'm1');
      expect(record.biggestWinWinnerName, 'Alice');
      expect(record.winShare, closeTo(6 / 9, 0.0001));
    });

    test('wählt größeren Sieg aus Gegenrichtung', () {
      final record = HeadToHeadMappers.record(
        {
          'games': 4,
          'wins': 1,
          'losses': 3,
          'ties': 0,
          'biggest_win_margin': 10.0,
        },
        managerId: 'm1',
        opponentId: 'm2',
        managerName: 'Alice',
        opponentName: 'Bob',
        reverseBiggestWinMargin: 35.5,
      );

      expect(record!.biggestWinMargin, 35.5);
      expect(record.biggestWinWinnerId, 'm2');
      expect(record.biggestWinWinnerName, 'Bob');
    });

    test('parst num-Werte (PostgREST liefert oft num statt int)', () {
      final record = HeadToHeadMappers.record(
        {
          'games': 4.0,
          'wins': 2.0,
          'losses': 2.0,
          'ties': 0.0,
          'avg_pf': 100,
          'avg_pa': 90,
          'biggest_win_margin': 15,
        },
        managerId: 'a',
        opponentId: 'b',
        managerName: 'A',
        opponentName: 'B',
      );

      expect(record!.games, 4);
      expect(record.wins, 2);
      expect(record.avgPf, 100.0);
    });

    test('liefert null bei fehlender Row oder 0 Spielen', () {
      expect(
        HeadToHeadMappers.record(
          null,
          managerId: 'a',
          opponentId: 'b',
          managerName: 'A',
          opponentName: 'B',
        ),
        isNull,
      );
      expect(
        HeadToHeadMappers.record(
          {'games': 0, 'wins': 0, 'losses': 0, 'ties': 0},
          managerId: 'a',
          opponentId: 'b',
          managerName: 'A',
          opponentName: 'B',
        ),
        isNull,
      );
    });
  });
}
