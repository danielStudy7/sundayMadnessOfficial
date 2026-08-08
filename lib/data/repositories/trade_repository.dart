import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/trade.dart';
import 'package:sunday_madness_official/data/models/trade_item.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table access for trades and trade items.
class TradeRepository with SupabaseRepositoryBase {
  TradeRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<Trade>> fetchTrades(String seasonId) async {
    final rows = await client
        .from('trades')
        .select()
        .eq('season_id', seasonId)
        .order('executed_at', ascending: false);
    return mapRows(rows).map(Trade.fromJson).toList(growable: false);
  }

  Future<Trade?> fetchTrade(String id) async {
    final row = await client.from('trades').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return Trade.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<TradeItem>> fetchTradeItems(String tradeId) async {
    final rows =
        await client.from('trade_items').select().eq('trade_id', tradeId);
    return mapRows(rows).map(TradeItem.fromJson).toList(growable: false);
  }

  Future<List<TradeItem>> fetchTradeItemsForSeason(String seasonId) async {
    final trades = await fetchTrades(seasonId);
    if (trades.isEmpty) return const [];

    final tradeIds = trades.map((t) => t.id).toList(growable: false);
    final rows =
        await client.from('trade_items').select().inFilter('trade_id', tradeIds);
    return mapRows(rows).map(TradeItem.fromJson).toList(growable: false);
  }
}
