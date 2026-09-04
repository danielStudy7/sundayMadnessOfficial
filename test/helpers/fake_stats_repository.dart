import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/goat_ranking_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/league_stats.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/luck_index_row.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/rivalry_pair.dart';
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
              allTime: [
                AllTimeStatsRow(
                  managerId: 'm1',
                  displayName: 'Alice',
                  seasons: 4,
                  totalPf: 5304.5,
                  totalPa: 4980.0,
                  wins: 31,
                  losses: 17,
                  ties: 0,
                  games: 48,
                  playoffAppearances: 3,
                  ppg: 110.5,
                  papg: 103.8,
                  winPct: 0.646,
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
      rivalries: _stats.rivalries,
      allTime: _stats.allTime,
    );
  }
}
