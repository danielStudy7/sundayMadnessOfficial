/// Entscheidungen für den inkrementellen Sleeper-Sync.
class ExistingSleeperMatchup {
  const ExistingSleeperMatchup({
    required this.id,
    required this.week,
    required this.homeManagerId,
    required this.awayManagerId,
    required this.isFinal,
  });

  final String id;
  final int week;
  final String homeManagerId;
  final String awayManagerId;
  final bool isFinal;
}

class IncomingSleeperMatchup {
  const IncomingSleeperMatchup({
    required this.week,
    required this.homeManagerId,
    required this.awayManagerId,
    required this.homePoints,
    required this.awayPoints,
    required this.isFinal,
    required this.isPlayoff,
    required this.isConsolation,
  });

  final int week;
  final String homeManagerId;
  final String awayManagerId;
  final double homePoints;
  final double awayPoints;
  final bool isFinal;
  final bool isPlayoff;
  final bool isConsolation;
}

enum MatchupWriteKind { insert, updateOpen, skipFinal, skipCompleteSeason }

class MatchupWriteDecision {
  const MatchupWriteDecision({required this.kind, this.existingId});

  final MatchupWriteKind kind;
  final String? existingId;
}

abstract final class SleeperIncrementalSync {
  static String unorderedPairKey(int week, String managerA, String managerB) {
    return managerA.compareTo(managerB) < 0
        ? '$week:$managerA:$managerB'
        : '$week:$managerB:$managerA';
  }

  static Map<String, ExistingSleeperMatchup> indexExistingMatchups(
    Iterable<ExistingSleeperMatchup> rows,
  ) {
    return {
      for (final row in rows)
        unorderedPairKey(row.week, row.homeManagerId, row.awayManagerId): row,
    };
  }

  static MatchupWriteDecision decideMatchupWrite({
    required IncomingSleeperMatchup incoming,
    required ExistingSleeperMatchup? existing,
    required bool seasonCompleteLocally,
  }) {
    if (existing == null) {
      if (seasonCompleteLocally) {
        return const MatchupWriteDecision(
          kind: MatchupWriteKind.skipCompleteSeason,
        );
      }
      return const MatchupWriteDecision(kind: MatchupWriteKind.insert);
    }
    if (existing.isFinal) {
      return MatchupWriteDecision(
        kind: MatchupWriteKind.skipFinal,
        existingId: existing.id,
      );
    }
    if (seasonCompleteLocally) {
      return MatchupWriteDecision(
        kind: MatchupWriteKind.skipCompleteSeason,
        existingId: existing.id,
      );
    }
    return MatchupWriteDecision(
      kind: MatchupWriteKind.updateOpen,
      existingId: existing.id,
    );
  }

  /// Ordnet Sleeper-Punkte der gespeicherten Home/Away-Seite zu.
  static ({double homePoints, double awayPoints}) pointsForExistingSides({
    required ExistingSleeperMatchup existing,
    required IncomingSleeperMatchup incoming,
  }) {
    final byManager = {
      incoming.homeManagerId: incoming.homePoints,
      incoming.awayManagerId: incoming.awayPoints,
    };
    return (
      homePoints: byManager[existing.homeManagerId] ?? incoming.homePoints,
      awayPoints: byManager[existing.awayManagerId] ?? incoming.awayPoints,
    );
  }

  static bool shouldSkipExistingTrade(String? existingTradeId) {
    return existingTradeId != null && existingTradeId.isNotEmpty;
  }

  static bool shouldSkipCompleteSeasonOverwrite({required bool? isComplete}) {
    return isComplete == true;
  }

  static bool shouldInsertSeasonEntry({
    required Set<String> existingManagerIds,
    required String managerId,
    required bool seasonCompleteLocally,
  }) {
    if (!seasonCompleteLocally) {
      return true;
    }
    return !existingManagerIds.contains(managerId);
  }
}
