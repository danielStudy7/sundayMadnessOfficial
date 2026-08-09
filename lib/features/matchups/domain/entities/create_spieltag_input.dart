import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pair_input.dart';

/// Spieltag mit einer oder mehreren Paarungen (Teilpaarung erlaubt).
class CreateSpieltagInput {
  const CreateSpieltagInput({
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
