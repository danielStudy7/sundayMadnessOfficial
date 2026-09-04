import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';

/// Aggregat für alle Stats-Tabs einer Liga.
class LeagueStats {
  const LeagueStats({
    required this.leagueId,
    required this.goatRanking,
    required this.luckIndex,
    required this.rivalries,
    this.allTime = const <AllTimeStatsRow>[],
  });

  const LeagueStats.empty(this.leagueId)
      : goatRanking = const <GoatRankingRow>[],
        luckIndex = const <LuckIndexRow>[],
        rivalries = const <RivalryPair>[],
        allTime = const <AllTimeStatsRow>[];

  final String leagueId;
  final List<GoatRankingRow> goatRanking;
  final List<LuckIndexRow> luckIndex;
  final List<RivalryPair> rivalries;

  /// Karriere-Werte je Manager, alphabetisch sortiert (kein Ranking).
  final List<AllTimeStatsRow> allTime;

  bool get isCompletelyEmpty =>
      goatRanking.isEmpty &&
      luckIndex.isEmpty &&
      rivalries.isEmpty &&
      allTime.isEmpty;
}
