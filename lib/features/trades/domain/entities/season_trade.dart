import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_detail.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_side.dart';

/// Ein Trade inkl. Items und bewerteten Seiten (Trade-Sieger).
class SeasonTrade {
  const SeasonTrade({
    required this.id,
    required this.seasonId,
    required this.sides,
    required this.items,
    this.week,
    this.executedAt,
    this.note,
  });

  final String id;
  final String seasonId;
  final int? week;
  final DateTime? executedAt;
  final String? note;
  final List<TradeSide> sides;
  final List<TradeItemDetail> items;

  TradeSide? get winner {
    for (final side in sides) {
      if (side.isWinner) {
        return side;
      }
    }
    return null;
  }
}
