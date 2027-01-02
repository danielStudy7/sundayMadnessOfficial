import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/achievements/domain/achievement_rules.dart';

void main() {
  AchievementSeasonSnapshot season({
    required bool complete,
    List<AchievementSeasonEntry>? entries,
    List<AchievementMatchup>? matchups,
    String? championId = 'm1',
    String? runnerUpId = 'm2',
    String? toiletBowlId = 'm4',
  }) {
    return AchievementSeasonSnapshot(
      seasonId: 's1',
      leagueId: 'l1',
      isComplete: complete,
      regularSeasonGames: 3,
      numTeams: 4,
      championId: championId,
      runnerUpId: runnerUpId,
      toiletBowlId: toiletBowlId,
      entries:
          entries ??
          const [
            AchievementSeasonEntry(
              managerId: 'm1',
              wins: 3,
              losses: 0,
              ties: 0,
              pointsFor: 400,
              madePlayoffs: true,
              finalRank: 1,
            ),
            AchievementSeasonEntry(
              managerId: 'm2',
              wins: 2,
              losses: 1,
              ties: 0,
              pointsFor: 350,
              madePlayoffs: true,
              finalRank: 2,
            ),
            AchievementSeasonEntry(
              managerId: 'm3',
              wins: 1,
              losses: 2,
              ties: 0,
              pointsFor: 300,
              madePlayoffs: true,
              finalRank: 3,
            ),
            AchievementSeasonEntry(
              managerId: 'm4',
              wins: 0,
              losses: 3,
              ties: 0,
              pointsFor: 250,
              madePlayoffs: false,
              finalRank: 4,
            ),
          ],
      matchups:
          matchups ??
          const [
            AchievementMatchup(
              week: 1,
              homeManagerId: 'm1',
              awayManagerId: 'm4',
              homePoints: 140,
              awayPoints: 80,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
            AchievementMatchup(
              week: 1,
              homeManagerId: 'm2',
              awayManagerId: 'm3',
              homePoints: 120,
              awayPoints: 90,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
            AchievementMatchup(
              week: 2,
              homeManagerId: 'm1',
              awayManagerId: 'm3',
              homePoints: 130,
              awayPoints: 100,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
            AchievementMatchup(
              week: 2,
              homeManagerId: 'm2',
              awayManagerId: 'm4',
              homePoints: 110,
              awayPoints: 70,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
            AchievementMatchup(
              week: 3,
              homeManagerId: 'm1',
              awayManagerId: 'm2',
              homePoints: 130,
              awayPoints: 120,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
            AchievementMatchup(
              week: 3,
              homeManagerId: 'm3',
              awayManagerId: 'm4',
              homePoints: 110,
              awayPoints: 100,
              isFinal: true,
              isPlayoff: false,
              isConsolation: false,
            ),
          ],
    );
  }

  bool has(List<AchievementAward> awards, String managerId, String code) {
    return awards.any(
      (award) => award.managerId == managerId && award.code == code,
    );
  }

  group('AchievementRules', () {
    test('vergibt Perfect Season nicht vor Saisonende', () {
      final awards = AchievementRules.seasonAwards(season(complete: false));
      expect(awards, isEmpty);
    });

    test('vergibt Perfect Season, Champion und Sacko nach Abschluss', () {
      final awards = AchievementRules.seasonAwards(season(complete: true));
      expect(has(awards, 'm1', 'perfect_regular'), isTrue);
      expect(has(awards, 'm1', 'champion'), isTrue);
      expect(has(awards, 'm4', 'sacko'), isTrue);
      expect(has(awards, 'm1', 'highest_week'), isTrue);
    });

    test('vergibt Weekly High, Luck und Comeback nur mit Matchups', () {
      final withoutMatchups = AchievementRules.seasonAwards(
        season(complete: true, matchups: const []),
      );
      expect(has(withoutMatchups, 'm1', 'perfect_regular'), isTrue);
      expect(withoutMatchups.any((a) => a.code == 'highest_week'), isFalse);
      expect(withoutMatchups.any((a) => a.code == 'lucky_devil'), isFalse);
      expect(withoutMatchups.any((a) => a.code == 'comeback_king'), isFalse);
    });

    test('Comeback King braucht Playoffs nach schwachem Start', () {
      // Nach Woche 1 (Drittel von 3) ist m3 Letzter, schafft aber Playoffs.
      final awards = AchievementRules.seasonAwards(season(complete: true));
      expect(has(awards, 'm3', 'comeback_king'), isTrue);
      expect(has(awards, 'm1', 'comeback_king'), isFalse);
    });

    test('Karriere-Badges für GOAT und Dauerzweiter', () {
      final awards = AchievementRules.careerAwards(
        const CareerAchievementInput(
          leagueId: 'l1',
          titlesByManager: {'m1': 2, 'm2': 0, 'm3': 0},
          runnerUpsByManager: {'m1': 0, 'm2': 2, 'm3': 1},
          goatManagerIds: ['m1'],
        ),
      );
      expect(has(awards, 'm1', 'goat'), isTrue);
      expect(has(awards, 'm2', 'bridesmaid'), isTrue);
      expect(has(awards, 'm3', 'bridesmaid'), isFalse);
      expect(has(awards, 'm1', 'bridesmaid'), isFalse);
    });

    test('zweite Auswertung bleibt idempotent in der Award-Menge', () {
      final first = AchievementRules.seasonAwards(season(complete: true));
      final second = AchievementRules.seasonAwards(season(complete: true));
      expect(first.toSet(), second.toSet());
      expect(first.length, first.toSet().length);
    });
  });
}
