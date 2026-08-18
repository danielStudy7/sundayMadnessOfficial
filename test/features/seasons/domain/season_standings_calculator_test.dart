import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_matchup_result.dart';
import 'package:sunday_madness_official/features/seasons/domain/season_standings_calculator.dart';

void main() {
  group('SeasonStandingsCalculator', () {
    const alice = 'alice';
    const bob = 'bob';
    const cara = 'cara';

    test('zählt nur finale Regular-Season-Matchups', () {
      final totals = SeasonStandingsCalculator.aggregate(
        managerIds: const [alice, bob, cara],
        matchups: const [
          SeasonMatchupResult(
            homeManagerId: alice,
            awayManagerId: bob,
            homePoints: 120,
            awayPoints: 100,
            isFinal: true,
            isPlayoff: false,
            isConsolation: false,
          ),
          SeasonMatchupResult(
            homeManagerId: alice,
            awayManagerId: cara,
            homePoints: 90,
            awayPoints: 90,
            isFinal: true,
            isPlayoff: false,
            isConsolation: false,
          ),
          SeasonMatchupResult(
            homeManagerId: alice,
            awayManagerId: bob,
            homePoints: 200,
            awayPoints: 10,
            isFinal: true,
            isPlayoff: true,
            isConsolation: false,
          ),
          SeasonMatchupResult(
            homeManagerId: bob,
            awayManagerId: cara,
            homePoints: 80,
            awayPoints: 70,
            isFinal: false,
            isPlayoff: false,
            isConsolation: false,
          ),
          SeasonMatchupResult(
            homeManagerId: cara,
            awayManagerId: bob,
            homePoints: 50,
            awayPoints: 40,
            isFinal: true,
            isPlayoff: false,
            isConsolation: true,
          ),
        ],
      );

      expect(totals[alice]!.wins, 1);
      expect(totals[alice]!.ties, 1);
      expect(totals[alice]!.losses, 0);
      expect(totals[alice]!.pointsFor, 210);
      expect(totals[alice]!.pointsAgainst, 190);

      expect(totals[bob]!.wins, 0);
      expect(totals[bob]!.losses, 1);
      expect(totals[bob]!.pointsFor, 100);

      expect(totals[cara]!.ties, 1);
      expect(totals[cara]!.wins, 0);
      expect(totals[cara]!.pointsFor, 90);
    });

    test('Rang nach Wins, dann Points-For', () {
      final totals = {
        alice: ManagerStandingTotals(wins: 8, pointsFor: 1100),
        bob: ManagerStandingTotals(wins: 8, pointsFor: 1300),
        cara: ManagerStandingTotals(wins: 5, pointsFor: 1400),
      };

      final ranks = SeasonStandingsCalculator.ranksByWinsThenPf(totals);
      expect(ranks[bob], 1);
      expect(ranks[alice], 2);
      expect(ranks[cara], 3);
    });
  });
}
