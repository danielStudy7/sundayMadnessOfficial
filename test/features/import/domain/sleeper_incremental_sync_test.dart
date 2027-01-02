import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/import/domain/sleeper_incremental_sync.dart';

void main() {
  const incoming = IncomingSleeperMatchup(
    week: 3,
    homeManagerId: 'a',
    awayManagerId: 'b',
    homePoints: 110,
    awayPoints: 90,
    isFinal: true,
    isPlayoff: false,
    isConsolation: false,
  );

  group('SleeperIncrementalSync', () {
    test('legt fehlende Paarungen unabhängig von Home/Away an', () {
      final existing = SleeperIncrementalSync.indexExistingMatchups(const [
        ExistingSleeperMatchup(
          id: 'mu-1',
          week: 3,
          homeManagerId: 'b',
          awayManagerId: 'a',
          isFinal: false,
        ),
      ]);
      final found =
          existing[SleeperIncrementalSync.unorderedPairKey(3, 'a', 'b')];
      expect(found?.id, 'mu-1');

      final decision = SleeperIncrementalSync.decideMatchupWrite(
        incoming: incoming,
        existing: found,
        seasonCompleteLocally: false,
      );
      expect(decision.kind, MatchupWriteKind.updateOpen);
    });

    test('lässt finalisierte Spieltage unverändert', () {
      final decision = SleeperIncrementalSync.decideMatchupWrite(
        incoming: incoming,
        existing: const ExistingSleeperMatchup(
          id: 'mu-final',
          week: 3,
          homeManagerId: 'a',
          awayManagerId: 'b',
          isFinal: true,
        ),
        seasonCompleteLocally: false,
      );
      expect(decision.kind, MatchupWriteKind.skipFinal);
      expect(decision.existingId, 'mu-final');
    });

    test('aktualisiert offene Spieltage der laufenden Saison', () {
      final decision = SleeperIncrementalSync.decideMatchupWrite(
        incoming: incoming,
        existing: const ExistingSleeperMatchup(
          id: 'mu-open',
          week: 3,
          homeManagerId: 'a',
          awayManagerId: 'b',
          isFinal: false,
        ),
        seasonCompleteLocally: false,
      );
      expect(decision.kind, MatchupWriteKind.updateOpen);
    });

    test('ordnet Punkte der gespeicherten Home/Away-Seite zu', () {
      final mapped = SleeperIncrementalSync.pointsForExistingSides(
        existing: const ExistingSleeperMatchup(
          id: 'mu-1',
          week: 3,
          homeManagerId: 'b',
          awayManagerId: 'a',
          isFinal: false,
        ),
        incoming: incoming,
      );
      expect(mapped.homePoints, 90);
      expect(mapped.awayPoints, 110);
    });

    test('fügt in abgeschlossenen Saisons keine neuen Paarungen ein', () {
      final decision = SleeperIncrementalSync.decideMatchupWrite(
        incoming: incoming,
        existing: null,
        seasonCompleteLocally: true,
      );
      expect(decision.kind, MatchupWriteKind.skipCompleteSeason);
    });

    test('fügt neue Paarungen ein', () {
      final decision = SleeperIncrementalSync.decideMatchupWrite(
        incoming: incoming,
        existing: null,
        seasonCompleteLocally: false,
      );
      expect(decision.kind, MatchupWriteKind.insert);
    });

    test('überspringt bereits importierte Trades und schützt Punkte', () {
      expect(SleeperIncrementalSync.shouldSkipExistingTrade('trade-1'), isTrue);
      expect(SleeperIncrementalSync.shouldSkipExistingTrade(null), isFalse);
    });

    test('überschreibt abgeschlossene Saisons nicht', () {
      expect(
        SleeperIncrementalSync.shouldSkipCompleteSeasonOverwrite(
          isComplete: true,
        ),
        isTrue,
      );
      expect(
        SleeperIncrementalSync.shouldInsertSeasonEntry(
          existingManagerIds: {'m1'},
          managerId: 'm1',
          seasonCompleteLocally: true,
        ),
        isFalse,
      );
      expect(
        SleeperIncrementalSync.shouldInsertSeasonEntry(
          existingManagerIds: {'m1'},
          managerId: 'm2',
          seasonCompleteLocally: true,
        ),
        isTrue,
      );
    });
  });
}
