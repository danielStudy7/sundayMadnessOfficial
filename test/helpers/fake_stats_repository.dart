import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/toilet_bowl_row.dart';
import 'package:sunday_madness_official/features/stats/domain/repositories/stats_repository.dart';

class FakeStatsRepository implements StatsRepository {
  FakeStatsRepository({LeagueStats? stats})
      : _stats = stats ??
            const LeagueStats(
              leagueId: '42',
              goatRanking: [
                GoatRankingRow(
                  managerId: 'm1',
                  displayName: 'Alice',
                  championships: 2,
                  playoffAppearances: 4,
                  goatScore: 150.2,
                  winPct: 0.65,
                  ppg: 110.5,
                ),
              ],
              luckIndex: [
                LuckIndexRow(
                  managerId: 'm1',
                  displayName: 'Alice',
                  luck: 0.05,
                  actualWinPct: 0.6,
                  expectedWinPct: 0.55,
                ),
              ],
              toiletBowl: [
                ToiletBowlRow(
                  managerId: 'm2',
                  displayName: 'Bob',
                  lastPlaces: 2,
                  bestFinish: 3,
                  avgFinish: 6.5,
                ),
              ],
              rivalries: [
                RivalryPair(
                  managerAId: 'm1',
                  managerBId: 'm2',
                  managerAName: 'Alice',
                  managerBName: 'Bob',
                  totalGames: 12,
                  balance: 2,
                ),
              ],
            );

  LeagueStats _stats;

  set stats(LeagueStats value) => _stats = value;

  @override
  Future<LeagueStats> fetchLeagueStats(String leagueId) async {
    return LeagueStats(
      leagueId: leagueId,
      goatRanking: _stats.goatRanking,
      luckIndex: _stats.luckIndex,
      toiletBowl: _stats.toiletBowl,
      rivalries: _stats.rivalries,
    );
  }
}
