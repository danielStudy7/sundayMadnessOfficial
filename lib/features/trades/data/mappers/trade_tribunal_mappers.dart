import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_player.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_side.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_evaluation_side.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_vote_option.dart';

abstract final class TradeTribunalMappers {
  static BlindTradeSide blindSide(Map<String, dynamic> row) {
    return BlindTradeSide(
      managerId: row['manager_id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      playersReceived: _asInt(row['players_received']),
      players: _players(row['players']),
    );
  }

  static TradeEvaluationSide evaluationSide(Map<String, dynamic> row) {
    return TradeEvaluationSide(
      managerId: row['manager_id'] as String,
      displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      playersReceived: _asInt(row['players_received']),
      pointsReceived: _asDouble(row['points_received']),
    );
  }

  static TradeTribunal tribunal({
    required Map<String, dynamic> tradeRow,
    required List<Map<String, dynamic>> sideRows,
    required Map<String, dynamic>? summaryRow,
    required Map<String, dynamic>? myVoteRow,
    required List<Map<String, dynamic>> breakdownRows,
    required List<Map<String, dynamic>> evaluationRows,
  }) {
    final hasVoted =
        (summaryRow?['has_voted'] as bool? ?? false) || myVoteRow != null;
    final myWinnerId = myVoteRow?['winner_manager_id'] as String?;
    final myIsFair = myVoteRow != null && myWinnerId == null;

    final breakdown = <TradeVoteOption>[
      for (final row in breakdownRows)
        TradeVoteOption(
          winnerManagerId: row['winner_manager_id'] as String?,
          label: (row['label'] as String?) ?? 'Fairer Deal',
          votes: _asInt(row['votes']),
          pct: _asDouble(row['pct']) ?? 0,
          isMyVote: hasVoted &&
              _sameVoteChoice(
                optionWinnerId: row['winner_manager_id'] as String?,
                myWinnerId: myWinnerId,
                myIsFair: myIsFair,
              ),
        ),
    ];
    breakdown.sort((a, b) => b.votes.compareTo(a.votes));

    return TradeTribunal(
      tradeId: tradeRow['id'] as String,
      seasonId: tradeRow['season_id'] as String,
      week: _asIntNullable(tradeRow['week']),
      executedAt: _asDate(tradeRow['executed_at']),
      note: tradeRow['note'] as String?,
      sides: [for (final row in sideRows) blindSide(row)],
      hasVoted: hasVoted,
      totalVotes: _asInt(summaryRow?['total_votes']),
      myWinnerManagerId: myWinnerId,
      myVoteIsFair: myIsFair,
      myComment: myVoteRow?['comment'] as String?,
      breakdown: hasVoted ? breakdown : const [],
      evaluation: [
        for (final row in evaluationRows) evaluationSide(row),
      ],
    );
  }

  static bool _sameVoteChoice({
    required String? optionWinnerId,
    required String? myWinnerId,
    required bool myIsFair,
  }) {
    if (myIsFair) return optionWinnerId == null;
    return optionWinnerId != null && optionWinnerId == myWinnerId;
  }

  static List<BlindTradePlayer> _players(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          BlindTradePlayer(
            name: (item['name'] as String?)?.trim().isNotEmpty == true
                ? item['name'] as String
                : 'Unbekannt',
            position: item['position'] as String?,
            nflTeam: item['nfl_team'] as String?,
          ),
    ];
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }

  static int? _asIntNullable(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return null;
  }

  static DateTime? _asDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
