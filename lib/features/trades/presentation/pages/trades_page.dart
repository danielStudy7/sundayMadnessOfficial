import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_season_option.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/create_trade_sheet.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/edit_trade_points_dialog.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/trade_card.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/trade_empty_state.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/trade_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Trade-Historie je Saison mit Sieger aus `v_trade_evaluation`.
class TradesPage extends ConsumerWidget {
  const TradesPage({required this.leagueId, super.key});

  static const String routeName = 'league-trades';

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsync = ref.watch(tradeSeasonsProvider(leagueId));
    final canManage = _canManage(ref, leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trades'),
        leading: IconButton(
          tooltip: 'Zum Feed',
          onPressed: () => context.go(AppRoutes.leagueFeed(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _openCreate(context, ref),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Trade'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(tradeSeasonsProvider(leagueId));
            final seasonId =
                ref.read(effectiveTradeSeasonIdProvider(leagueId)).valueOrNull;
            if (seasonId != null) {
              ref.invalidate(seasonTradesProvider(seasonId));
            }
            try {
              await ref.read(tradeSeasonsProvider(leagueId).future);
            } on Object {
              // Fehler steckt im AsyncValue.
            }
          },
          child: seasonsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => TradeErrorView(
              error: error,
              onRetry: () => ref.invalidate(tradeSeasonsProvider(leagueId)),
            ),
            data: (seasons) {
              if (seasons.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: const [
                    TradeEmptyState(
                      icon: Icons.calendar_month_outlined,
                      title: 'Keine Saisons',
                      body:
                          'Importiere zuerst Saisons, bevor du Trades '
                          'erfassen oder ansehen kannst.',
                    ),
                  ],
                );
              }

              final seasonId = ref
                      .watch(effectiveTradeSeasonIdProvider(leagueId))
                      .valueOrNull ??
                  seasons.first.id;
              final selected = seasons.firstWhere(
                (s) => s.id == seasonId,
                orElse: () => seasons.first,
              );

              return _TradesBody(
                leagueId: leagueId,
                seasons: seasons,
                selected: selected,
                canManage: canManage,
                onSeasonSelected: (id) {
                  ref.read(selectedSeasonIdProvider(leagueId).notifier).state =
                      id;
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context, WidgetRef ref) async {
    final seasons =
        ref.read(tradeSeasonsProvider(leagueId)).valueOrNull ?? const [];
    if (seasons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keine Saison zum Erfassen vorhanden.')),
      );
      return;
    }
    final seasonId =
        ref.read(effectiveTradeSeasonIdProvider(leagueId)).valueOrNull ??
            seasons.first.id;
    final season = seasons.firstWhere(
      (s) => s.id == seasonId,
      orElse: () => seasons.first,
    );

    final created = await CreateTradeSheet.show(
      context,
      seasonId: season.id,
      seasonYear: season.year,
    );
    if (created == true) {
      ref.invalidate(seasonTradesProvider(season.id));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(TradeMessages.tradeCreated)),
        );
      }
    }
  }

  static bool _canManage(WidgetRef ref, String leagueId) {
    final memberships = ref.watch(myLeaguesProvider).asData?.value;
    if (memberships != null) {
      for (final membership in memberships) {
        if (membership.league.id == leagueId) {
          return membership.role.canManageLeague;
        }
      }
    }

    final roleAsync = ref.watch(myLeagueRoleProvider(leagueId));
    if (roleAsync.hasError) {
      return true;
    }
    if (roleAsync.isLoading && memberships == null) {
      return true;
    }
    return roleAsync.asData?.value?.canManageLeague ?? true;
  }
}

class _TradesBody extends ConsumerWidget {
  const _TradesBody({
    required this.leagueId,
    required this.seasons,
    required this.selected,
    required this.canManage,
    required this.onSeasonSelected,
  });

  final String leagueId;
  final List<TradeSeasonOption> seasons;
  final TradeSeasonOption selected;
  final bool canManage;
  final ValueChanged<String> onSeasonSelected;

  Future<void> _editPoints(
    BuildContext context,
    WidgetRef ref,
    SeasonTrade trade,
  ) async {
    final updated = await EditTradePointsDialog.show(context, trade: trade);
    if (updated == true) {
      ref.invalidate(seasonTradesProvider(selected.id));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(TradeMessages.pointsUpdated)),
        );
      }
    }
  }

  Future<void> _deleteTrade(
    BuildContext context,
    WidgetRef ref,
    SeasonTrade trade,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Trade löschen?'),
          content: const Text(
            'Der Trade und alle zugehörigen Spieler-Items werden '
            'unwiderruflich entfernt.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(tradesRepositoryProvider).deleteTrade(trade.id);
      ref.invalidate(seasonTradesProvider(selected.id));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(TradeMessages.tradeDeleted)),
        );
      }
    } on Object catch (error) {
      if (!context.mounted) {
        return;
      }
      final message = error is TradeFailure
          ? TradeMessages.forFailure(error)
          : TradeMessages.forFailure(const TradeUnknownFailure());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tradesAsync = ref.watch(seasonTradesProvider(selected.id));
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Saison',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (seasons.length > 1)
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selected.id,
                  borderRadius: BorderRadius.circular(12),
                  items: [
                    for (final season in seasons)
                      DropdownMenuItem(
                        value: season.id,
                        child: Text(
                          season.isComplete
                              ? '${season.year}'
                              : '${season.year} · läuft',
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      onSeasonSelected(value);
                    }
                  },
                ),
              )
            else
              Text(
                '${selected.year}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Vergleich beider Seiten aus der Trade-Bewertung',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        tradesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: AppLoadingView(),
          ),
          error: (error, _) => TradeErrorView(
            error: error,
            onRetry: () =>
                ref.invalidate(seasonTradesProvider(selected.id)),
          ),
          data: (trades) => _TradesList(
            leagueId: leagueId,
            trades: trades,
            onEditPoints: canManage
                ? (trade) => _editPoints(context, ref, trade)
                : null,
            onDelete: canManage
                ? (trade) => _deleteTrade(context, ref, trade)
                : null,
          ),
        ),
      ],
    );
  }
}

class _TradesList extends StatelessWidget {
  const _TradesList({
    required this.leagueId,
    required this.trades,
    this.onEditPoints,
    this.onDelete,
  });

  final String leagueId;
  final List<SeasonTrade> trades;
  final ValueChanged<SeasonTrade>? onEditPoints;
  final ValueChanged<SeasonTrade>? onDelete;

  @override
  Widget build(BuildContext context) {
    if (trades.isEmpty) {
      return const TradeEmptyState(
        icon: Icons.swap_horiz_outlined,
        title: 'Noch keine Trades',
        body:
            'Admins können über „Trade“ einen Tausch erfassen. '
            'Der Sieger ergibt sich aus den Punkten nach dem Trade.',
      );
    }

    return Column(
      children: [
        for (var i = 0; i < trades.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          TradeCard(
            trade: trades[i],
            onOpenTribunal: () => context.push(
              AppRoutes.leagueTradeTribunal(leagueId, trades[i].id),
            ),
            onEditPoints: onEditPoints == null
                ? null
                : () => onEditPoints!(trades[i]),
            onDelete:
                onDelete == null ? null : () => onDelete!(trades[i]),
          ),
        ],
      ],
    );
  }
}
