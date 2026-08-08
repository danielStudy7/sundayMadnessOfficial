import 'package:sunday_madness_official/features/trades/domain/entities/create_trade_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/nfl_player.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_points_update.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_manager_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_season_option.dart';

/// Alle Methoden werfen bei Fehlern eine [TradeFailure].
abstract interface class TradesRepository {
  /// Saisons einer Liga (neueste zuerst).
  Future<List<TradeSeasonOption>> fetchSeasons(String leagueId);

  /// Trades einer Saison inkl. Items und Bewertung aus `v_trade_evaluation`.
  Future<List<SeasonTrade>> fetchSeasonTrades(String seasonId);

  /// Manager mit Season-Entry in der Saison (für das Erfassungsformular).
  Future<List<TradeManagerOption>> fetchSeasonManagers(String seasonId);

  /// NFL-Spieler per Name suchen (`ilike`).
  Future<List<NflPlayer>> searchPlayers(String query);

  /// Trade + Items anlegen; Spieler werden per Name gesucht oder neu angelegt.
  Future<void> createTrade(CreateTradeInput input);

  /// `points_after` für bestehende Trade-Items setzen (Sieger-Bewertung).
  Future<void> updateTradeItemPoints(List<TradeItemPointsUpdate> updates);

  /// Trade inkl. Items löschen (`trade_items` cascaden).
  Future<void> deleteTrade(String tradeId);
}
