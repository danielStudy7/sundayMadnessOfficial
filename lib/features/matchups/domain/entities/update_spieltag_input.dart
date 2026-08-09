import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pair_input.dart';

/// Ersetzt die Paarungen eines bestehenden Spieltags.
///
/// Bestehende Matchups mit gleicher Home/Away-Paarung bleiben erhalten
/// (Scores, Tipps, IDs). Entfernte Paare werden gelöscht; neue eingefügt.
class UpdateSpieltagInput {
  const UpdateSpieltagInput({
    required this.seasonId,
    required this.week,
    required this.pairs,
    this.isPlayoff = false,
    this.isConsolation = false,
  });

  final String seasonId;
  final int week;
  final List<MatchupPairInput> pairs;
  final bool isPlayoff;
  final bool isConsolation;
}
