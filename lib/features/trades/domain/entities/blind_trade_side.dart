import 'package:sunday_madness_official/features/trades/domain/entities/blind_trade_player.dart';

/// Eine Seite eines Trades ohne Punkte — Basis für die Tribunal-Abstimmung.
class BlindTradeSide {
  const BlindTradeSide({
    required this.managerId,
    required this.displayName,
    required this.playersReceived,
    required this.players,
  });

  final String managerId;
  final String displayName;
  final int playersReceived;
  final List<BlindTradePlayer> players;
}
