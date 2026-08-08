import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/all_time_stats.dart';
import 'package:sunday_madness_official/data/models/goat_ranking.dart';
import 'package:sunday_madness_official/data/models/head_to_head.dart';
import 'package:sunday_madness_official/data/models/luck_index.dart';
import 'package:sunday_madness_official/data/models/rivalry.dart';
import 'package:sunday_madness_official/data/models/toilet_bowl.dart';
import 'package:sunday_madness_official/data/models/trade_evaluation.dart';
import 'package:sunday_madness_official/data/models/trophy_room.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Read-only access to the analytics views from `0003_views.sql`.
class StatsRepository with SupabaseRepositoryBase {
  StatsRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  Future<List<AllTimeStats>> fetchAllTimeStats() async {
    final rows = await client.from('v_all_time_stats').select();
    return mapRows(rows).map(AllTimeStats.fromJson).toList(growable: false);
  }

  Future<List<GoatRanking>> fetchGoatRanking() async {
    final rows = await client.from('v_goat_ranking').select();
    return mapRows(rows).map(GoatRanking.fromJson).toList(growable: false);
  }

  Future<List<TrophyRoom>> fetchTrophyRoom() async {
    final rows = await client.from('v_trophy_room').select();
    return mapRows(rows).map(TrophyRoom.fromJson).toList(growable: false);
  }

  Future<List<HeadToHead>> fetchHeadToHead({String? managerId}) async {
    var query = client.from('v_head_to_head').select();
    if (managerId != null) {
      query = query.eq('manager_id', managerId);
    }
    final rows = await query;
    return mapRows(rows).map(HeadToHead.fromJson).toList(growable: false);
  }

  Future<List<Rivalry>> fetchRivalries() async {
    final rows = await client.from('v_rivalries').select();
    return mapRows(rows).map(Rivalry.fromJson).toList(growable: false);
  }

  Future<List<LuckIndex>> fetchLuckIndex() async {
    final rows = await client.from('v_luck_index').select();
    return mapRows(rows).map(LuckIndex.fromJson).toList(growable: false);
  }

  Future<List<ToiletBowl>> fetchToiletBowl() async {
    final rows = await client.from('v_toilet_bowl').select();
    return mapRows(rows).map(ToiletBowl.fromJson).toList(growable: false);
  }

  Future<List<TradeEvaluation>> fetchTradeEvaluations({
    String? seasonId,
    String? tradeId,
  }) async {
    var query = client.from('v_trade_evaluation').select();
    if (seasonId != null) {
      query = query.eq('season_id', seasonId);
    }
    if (tradeId != null) {
      query = query.eq('trade_id', tradeId);
    }
    final rows = await query;
    return mapRows(rows).map(TradeEvaluation.fromJson).toList(growable: false);
  }
}
