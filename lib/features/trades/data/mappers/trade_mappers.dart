import 'package:sunday_madness_official/features/trades/domain/entities/nfl_player.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_detail.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_manager_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_season_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_side.dart';

/// Übersetzt PostgREST-Rows für Trades und Bewertungen.
abstract final class TradeMappers {
  static TradeSeasonOption season(Map<String, dynamic> row) {
    return TradeSeasonOption(
      id: row['id'] as String,
      year: asInt(row['year']),
      isComplete: (row['is_complete'] as bool?) ?? false,
    );
  }

  static TradeManagerOption manager(Map<String, dynamic> row) {
    return TradeManagerOption(
      id: row['id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
    );
  }

  static NflPlayer player(Map<String, dynamic> row) {
    return NflPlayer(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? 'Unbekannt',
      position: row['position'] as String?,
      nflTeam: row['nfl_team'] as String?,
    );
  }

  static TradeItemDetail item(Map<String, dynamic> row) {
    final player = row['nfl_players'];
    final playerMap =
        player is Map ? Map<String, dynamic>.from(player) : null;
    return TradeItemDetail(
      id: row['id'] as String,
      fromManagerId: row['from_manager_id'] as String,
      toManagerId: row['to_manager_id'] as String,
      playerId: row['player_id'] as String,
      playerName: (playerMap?['name'] as String?) ?? 'Unbekannt',
      pointsAfter: asDoubleOrNull(row['points_after']),
    );
  }

  /// Baut [SeasonTrade]-Liste aus trades + items + `v_trade_evaluation`.
  static List<SeasonTrade> seasonTrades({
    required List<Map<String, dynamic>> tradeRows,
    required List<Map<String, dynamic>> itemRows,
    required List<Map<String, dynamic>> evaluationRows,
  }) {
    final itemsByTrade = <String, List<TradeItemDetail>>{};
    for (final row in itemRows) {
      final tradeId = row['trade_id'] as String;
      itemsByTrade.putIfAbsent(tradeId, () => []).add(item(row));
    }

    final evalsByTrade = <String, List<Map<String, dynamic>>>{};
    for (final row in evaluationRows) {
      final tradeId = row['trade_id'] as String;
      evalsByTrade.putIfAbsent(tradeId, () => []).add(row);
    }

    return [
      for (final row in tradeRows)
        SeasonTrade(
          id: row['id'] as String,
          seasonId: row['season_id'] as String,
          week: asIntOrNull(row['week']),
          executedAt: asDate(row['executed_at']),
          note: row['note'] as String?,
          items: List<TradeItemDetail>.unmodifiable(
            itemsByTrade[row['id'] as String] ?? const [],
          ),
          sides: sidesForTrade(evalsByTrade[row['id'] as String] ?? const []),
        ),
    ];
  }

  /// Markiert den Empfänger mit den meisten `points_received` als Sieger.
  /// Bei Gleichstand oder fehlenden Punkten gibt es keinen Sieger.
  static List<TradeSide> sidesForTrade(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) {
      return const [];
    }

    double? maxPoints;
    var uniqueMax = false;
    for (final row in rows) {
      final points = asDoubleOrNull(row['points_received']);
      if (points == null) {
        continue;
      }
      if (maxPoints == null || points > maxPoints) {
        maxPoints = points;
        uniqueMax = true;
      } else if (points == maxPoints) {
        uniqueMax = false;
      }
    }

    return [
      for (final row in rows)
        TradeSide(
          managerId: row['manager_id'] as String,
          displayName: (row['display_name'] as String?) ?? 'Unbekannt',
          playersReceived: asInt(row['players_received']),
          pointsReceived: asDoubleOrNull(row['points_received']),
          isWinner: uniqueMax &&
              maxPoints != null &&
              asDoubleOrNull(row['points_received']) == maxPoints,
        ),
    ];
  }

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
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
    return null;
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
    return null;
  }

  static DateTime? asDate(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
