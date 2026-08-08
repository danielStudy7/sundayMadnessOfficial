import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/trades/data/mappers/trade_mappers.dart';

void main() {
  group('TradeMappers.sidesForTrade', () {
    test('markiert Seite mit mehr Punkten als Sieger', () {
      final sides = TradeMappers.sidesForTrade([
        {
          'manager_id': 'a',
          'display_name': 'Alice',
          'players_received': 2,
          'points_received': 120.5,
        },
        {
          'manager_id': 'b',
          'display_name': 'Bob',
          'players_received': 1,
          'points_received': 80.0,
        },
      ]);

      expect(sides, hasLength(2));
      expect(sides[0].isWinner, isTrue);
      expect(sides[1].isWinner, isFalse);
      expect(sides[0].pointsReceived, 120.5);
    });

    test('kein Sieger bei Gleichstand', () {
      final sides = TradeMappers.sidesForTrade([
        {
          'manager_id': 'a',
          'display_name': 'Alice',
          'players_received': 1,
          'points_received': 50,
        },
        {
          'manager_id': 'b',
          'display_name': 'Bob',
          'players_received': 1,
          'points_received': 50,
        },
      ]);

      expect(sides.every((s) => !s.isWinner), isTrue);
    });

    test('kein Sieger wenn Punkte fehlen', () {
      final sides = TradeMappers.sidesForTrade([
        {
          'manager_id': 'a',
          'display_name': 'Alice',
          'players_received': 1,
          'points_received': null,
        },
        {
          'manager_id': 'b',
          'display_name': 'Bob',
          'players_received': 1,
          'points_received': null,
        },
      ]);

      expect(sides.every((s) => !s.isWinner), isTrue);
    });
  });

  group('TradeMappers.seasonTrades', () {
    test('verbindet Trades, Items und Evaluation', () {
      final trades = TradeMappers.seasonTrades(
        tradeRows: [
          {
            'id': 't1',
            'season_id': 's1',
            'week': 4,
            'executed_at': '2024-10-01',
            'note': 'Blockbuster',
          },
        ],
        itemRows: [
          {
            'id': 'i1',
            'trade_id': 't1',
            'from_manager_id': 'a',
            'to_manager_id': 'b',
            'player_id': 'p1',
            'points_after': 40,
            'nfl_players': {'name': 'CMC'},
          },
        ],
        evaluationRows: [
          {
            'trade_id': 't1',
            'manager_id': 'b',
            'display_name': 'Bob',
            'players_received': 1,
            'points_received': 40,
          },
          {
            'trade_id': 't1',
            'manager_id': 'a',
            'display_name': 'Alice',
            'players_received': 0,
            'points_received': 10,
          },
        ],
      );

      expect(trades, hasLength(1));
      expect(trades.first.week, 4);
      expect(trades.first.note, 'Blockbuster');
      expect(trades.first.items.single.playerName, 'CMC');
      expect(trades.first.winner?.managerId, 'b');
    });
  });
}
