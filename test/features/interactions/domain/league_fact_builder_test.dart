import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_season.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/interactions/domain/entities/league_fact_snapshot.dart';
import 'package:sunday_madness_official/features/interactions/domain/league_fact_builder.dart';

void main() {
  const names = {'m1': 'Alice', 'm2': 'Bob', 'm3': 'Cara'};

  LeagueFactSnapshot snapshotWithTitles(List<String?> champions) {
    return LeagueFactSnapshot(
      leagueId: 'l1',
      managerNames: names,
      seasons: [
        for (var i = 0; i < champions.length; i++)
          LeagueFactSeason(
            seasonId: 's$i',
            year: 2020 + i,
            isComplete: true,
            championId: champions[i],
          ),
      ],
      weeklyScores: const [],
      matchups: const [],
      seasonPoints: const [],
    );
  }

  group('LeagueFactBuilder', () {
    test('macht bei Maximum einem Titel niemanden zum Rekordmeister', () {
      final facts = LeagueFactBuilder.build(
        snapshotWithTitles(const ['m1', 'm2', 'm3']),
      );
      expect(facts.where((fact) => fact.category == 'titles'), isEmpty);
      expect(facts.any((fact) => fact.fact.contains('Rekordmeister')), isFalse);
    });

    test('zählt Titel nur aus abgeschlossenen Saisons', () {
      final facts = LeagueFactBuilder.build(
        const LeagueFactSnapshot(
          leagueId: 'l1',
          managerNames: names,
          seasons: [
            LeagueFactSeason(
              seasonId: 's1',
              year: 2024,
              isComplete: true,
              championId: 'm1',
            ),
            LeagueFactSeason(
              seasonId: 's2',
              year: 2025,
              isComplete: false,
              championId: 'm1',
            ),
          ],
          weeklyScores: [],
          matchups: [],
          seasonPoints: [],
        ),
      );
      expect(facts.where((fact) => fact.category == 'titles'), isEmpty);
    });

    test('nennt den Rekordmeister erst ab zwei Titeln', () {
      final facts = LeagueFactBuilder.build(
        snapshotWithTitles(const ['m1', 'm1', 'm2']),
      );
      final titles = facts.where((fact) => fact.category == 'titles').toList();
      expect(titles, hasLength(1));
      expect(titles.single.managerId, 'm1');
      expect(titles.single.fact, contains('Alice'));
      expect(titles.single.fact, contains('2'));
    });

    test('nennt bei Gleichstand ab zwei Titeln alle Führenden', () {
      final facts = LeagueFactBuilder.build(
        snapshotWithTitles(const ['m1', 'm1', 'm2', 'm2']),
      );
      final titles = facts.where((fact) => fact.category == 'titles').single;
      expect(titles.fact, contains('Alice'));
      expect(titles.fact, contains('Bob'));
    });

    test('baut Wochenrekord und knappe Spiele aus Matchups', () {
      final facts = LeagueFactBuilder.build(
        const LeagueFactSnapshot(
          leagueId: 'l1',
          managerNames: names,
          seasons: [
            LeagueFactSeason(seasonId: 's1', year: 2025, isComplete: false),
          ],
          weeklyScores: [
            LeagueFactWeeklyScore(
              seasonId: 's1',
              year: 2025,
              week: 2,
              managerId: 'm1',
              score: 150,
            ),
            LeagueFactWeeklyScore(
              seasonId: 's1',
              year: 2025,
              week: 2,
              managerId: 'm2',
              score: 90,
            ),
          ],
          matchups: [
            LeagueFactMatchup(
              seasonId: 's1',
              year: 2025,
              week: 2,
              homeManagerId: 'm1',
              awayManagerId: 'm2',
              homePoints: 150,
              awayPoints: 90,
            ),
            LeagueFactMatchup(
              seasonId: 's1',
              year: 2025,
              week: 3,
              homeManagerId: 'm2',
              awayManagerId: 'm3',
              homePoints: 101,
              awayPoints: 100,
            ),
          ],
          seasonPoints: [
            LeagueFactSeasonPoints(
              seasonId: 's1',
              year: 2025,
              managerId: 'm1',
              pointsFor: 1500,
            ),
          ],
        ),
      );

      expect(
        facts.any(
          (fact) => fact.category == 'weekly_high' && fact.managerId == 'm1',
        ),
        isTrue,
      );
      expect(facts.any((fact) => fact.category == 'nailbiter'), isTrue);
      expect(facts.any((fact) => fact.category == 'blowout'), isTrue);
    });

    test('Fallback aus dem Dashboard enthält keinen Fehlertext', () {
      final facts = LeagueFactBuilder.fromDashboard(
        const LeagueDashboard(
          leagueId: 'l1',
          seasons: [DashboardSeason(id: 's1', year: 2025, isComplete: true)],
          selectedSeasonId: 's1',
          seasonYear: 2025,
          seasonComplete: true,
          standings: [],
          seasonChampion: DashboardHighlight(
            managerId: 'm1',
            displayName: 'Alice',
          ),
          goat: DashboardHighlight(managerId: 'm1', displayName: 'Alice'),
        ),
      );

      expect(facts, isNotEmpty);
      expect(
        facts.any((fact) => fact.fact.toLowerCase().contains('netzwerk')),
        isFalse,
      );
      expect(facts.any((fact) => fact.fact.contains('Alice')), isTrue);
    });
  });
}
