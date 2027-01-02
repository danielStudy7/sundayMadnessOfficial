import 'package:sunday_madness_official/features/interactions/domain/entities/daily_league_fact.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/rivalry_banner_info.dart';
import 'package:sunday_madness_official/features/interactions/domain/failures/interactions_failure.dart';
import 'package:sunday_madness_official/features/interactions/domain/repositories/interactions_repository.dart';

class FakeInteractionsRepository implements InteractionsRepository {
  FakeInteractionsRepository({this.fact, this.throwOnFact = false});

  DailyLeagueFact? fact;
  bool throwOnFact;

  @override
  Future<RivalryBannerInfo?> fetchRivalryBanner({
    required String leagueId,
    required String managerId,
  }) async {
    return null;
  }

  @override
  Future<DailyLeagueFact?> fetchRandomLeagueFact(String leagueId) async {
    if (throwOnFact) {
      throw const InteractionsNetworkFailure();
    }
    return fact;
  }
}
