/// Eingabe zum Anlegen eines Trades inkl. Items.
class CreateTradeInput {
  const CreateTradeInput({
    required this.seasonId,
    required this.items,
    this.week,
    this.executedAt,
    this.note,
  });

  final String seasonId;
  final int? week;
  final DateTime? executedAt;
  final String? note;
  final List<CreateTradeItemInput> items;
}

class CreateTradeItemInput {
  const CreateTradeItemInput({
    required this.fromManagerId,
    required this.toManagerId,
    required this.playerName,
    this.position,
    this.nflTeam,
    this.pointsAfter,
  });

  final String fromManagerId;
  final String toManagerId;
  final String playerName;
  final String? position;
  final String? nflTeam;
  final double? pointsAfter;
}
