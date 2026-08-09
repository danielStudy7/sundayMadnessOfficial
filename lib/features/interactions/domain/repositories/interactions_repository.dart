import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';

abstract class InteractionsRepository {
  /// Anstehendes Duell aus `v_rivalry_banner`, sonst ärgster Rivale aus
  /// `v_rivalries` inkl. H2H-Detail.
  Future<RivalryBannerInfo?> fetchRivalryBanner({
    required String leagueId,
    required String managerId,
  });

  /// Ein zufälliger Fakt via RPC `random_league_fact`.
  Future<DailyLeagueFact?> fetchRandomLeagueFact(String leagueId);
}
