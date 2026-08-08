import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';

/// Übersetzt PostgREST-Rows für Head-to-Head.
abstract final class HeadToHeadMappers {
  static List<HeadToHeadManager> managers(
    List<Map<String, dynamic>> rows,
  ) {
    final byId = <String, HeadToHeadManager>{};
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null || byId.containsKey(id)) {
        continue;
      }
      byId[id] = HeadToHeadManager(
        id: id,
        displayName: (row['display_name'] as String?) ?? 'Unbekannt',
      );
    }
    final list = byId.values.toList(growable: false)
      ..sort(
        (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
      );
    return list;
  }

  static HeadToHeadRecord? record(
    Map<String, dynamic>? row, {
    required String managerId,
    required String opponentId,
    required String managerName,
    required String opponentName,
  }) {
    if (row == null) {
      return null;
    }
    final games = asInt(row['games']);
    if (games <= 0) {
      return null;
    }
    return HeadToHeadRecord(
      managerId: managerId,
      opponentId: opponentId,
      managerName: managerName,
      opponentName: opponentName,
      games: games,
      wins: asInt(row['wins']),
      losses: asInt(row['losses']),
      ties: asInt(row['ties']),
      avgPf: asDoubleOrNull(row['avg_pf']),
      avgPa: asDoubleOrNull(row['avg_pa']),
      biggestWinMargin: asDoubleOrNull(row['biggest_win_margin']),
    );
  }

  static int asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  static double? asDoubleOrNull(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return null;
  }
}
