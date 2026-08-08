import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/toilet_bowl_row.dart';

/// Aggregat für alle Stats-Tabs einer Liga.
class LeagueStats {
  const LeagueStats({
    required this.leagueId,
    required this.goatRanking,
    required this.luckIndex,
    required this.toiletBowl,
    required this.rivalries,
  });

  const LeagueStats.empty(this.leagueId)
      : goatRanking = const <GoatRankingRow>[],
        luckIndex = const <LuckIndexRow>[],
        toiletBowl = const <ToiletBowlRow>[],
        rivalries = const <RivalryPair>[];

  final String leagueId;
  final List<GoatRankingRow> goatRanking;
  final List<LuckIndexRow> luckIndex;
  final List<ToiletBowlRow> toiletBowl;
  final List<RivalryPair> rivalries;

  bool get isCompletelyEmpty =>
      goatRanking.isEmpty &&
      luckIndex.isEmpty &&
      toiletBowl.isEmpty &&
      rivalries.isEmpty;
}
