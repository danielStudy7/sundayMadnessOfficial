import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/trades/data/supabase/supabase_trade_tribunal_repository.dart';
import 'package:sunday_madness_official/features/trades/data/supabase/supabase_trades_repository.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_manager_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_season_option.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';
import 'package:sunday_madness_official/features/trades/domain/repositories/trade_tribunal_repository.dart';
import 'package:sunday_madness_official/features/trades/domain/repositories/trades_repository.dart';

final tradesRepositoryProvider = Provider<TradesRepository>((ref) {
  return SupabaseTradesRepository();
});

final tradeTribunalRepositoryProvider = Provider<TradeTribunalRepository>((ref) {
  return SupabaseTradeTribunalRepository();
});

final tradeTribunalProvider =
    FutureProvider.autoDispose.family<TradeTribunal, String>((ref, tradeId) {
  ref.watch(currentUserProvider);
  return ref.watch(tradeTribunalRepositoryProvider).fetchTribunal(tradeId);
});

final tradeSeasonsProvider =
    FutureProvider.family<List<TradeSeasonOption>, String>((ref, leagueId) {
  ref.watch(currentUserProvider);
  return ref.watch(tradesRepositoryProvider).fetchSeasons(leagueId);
});

/// Effektive Saison-ID: Auswahl aus [selectedSeasonIdProvider] oder neueste.
final effectiveTradeSeasonIdProvider =
    Provider.family<AsyncValue<String?>, String>((ref, leagueId) {
  final seasonsAsync = ref.watch(tradeSeasonsProvider(leagueId));
  final selected = ref.watch(selectedSeasonIdProvider(leagueId));

  return seasonsAsync.whenData((seasons) {
    if (seasons.isEmpty) {
      return null;
    }
    if (selected != null) {
      for (final season in seasons) {
        if (season.id == selected) {
          return selected;
        }
      }
    }
    return seasons.first.id;
  });
});

final seasonTradesProvider =
    FutureProvider.family<List<SeasonTrade>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(tradesRepositoryProvider).fetchSeasonTrades(seasonId);
});

final tradeSeasonManagersProvider =
    FutureProvider.family<List<TradeManagerOption>, String>((ref, seasonId) {
  ref.watch(currentUserProvider);
  return ref.watch(tradesRepositoryProvider).fetchSeasonManagers(seasonId);
});
