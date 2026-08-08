import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/cast_trade_vote_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_tribunal.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/trade_error_view.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/tribunal_blind_sides.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/tribunal_resolution_section.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/tribunal_results_bars.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/tribunal_vote_panel.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Trade-Detail: blinde Seiten, Abstimmung, Ergebnis erst nach eigener Stimme.
class TradeTribunalPage extends ConsumerStatefulWidget {
  const TradeTribunalPage({
    required this.leagueId,
    required this.tradeId,
    super.key,
  });

  static const String routeName = 'league-trade-tribunal';

  final String leagueId;
  final String tradeId;

  @override
  ConsumerState<TradeTribunalPage> createState() => _TradeTribunalPageState();
}

class _TradeTribunalPageState extends ConsumerState<TradeTribunalPage> {
  final _commentController = TextEditingController();
  String? _selectedWinnerManagerId;
  bool _fairSelected = false;
  bool _selectionInitialized = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _syncSelectionFrom(TradeTribunal tribunal) {
    if (_selectionInitialized) return;
    setState(() {
      _selectionInitialized = true;
      if (tribunal.hasVoted) {
        _fairSelected = tribunal.myVoteIsFair;
        _selectedWinnerManagerId =
            tribunal.myVoteIsFair ? null : tribunal.myWinnerManagerId;
        final comment = tribunal.myComment;
        if (comment != null && comment.isNotEmpty) {
          _commentController.text = comment;
        }
      }
    });
  }

  Future<void> _submit(TradeTribunal tribunal) async {
    if (!_fairSelected && _selectedWinnerManagerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(TradeMessages.selectOption)),
      );
      return;
    }

    final managerId = await ref.read(currentManagerIdProvider.future);
    if (!mounted) return;
    if (managerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(TradeMessages.noManager)),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(tradeTribunalRepositoryProvider).castVote(
            CastTradeVoteInput(
              tradeId: widget.tradeId,
              voterManagerId: managerId,
              winnerManagerId: _fairSelected ? null : _selectedWinnerManagerId,
              comment: _commentController.text,
            ),
          );
      ref.invalidate(tradeTribunalProvider(widget.tradeId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(TradeMessages.voteSaved)),
        );
      }
    } on Object catch (error) {
      if (!mounted) return;
      final message = error is TradeFailure
          ? TradeMessages.forFailure(error)
          : TradeMessages.forFailure(const TradeUnknownFailure());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tribunalAsync = ref.watch(tradeTribunalProvider(widget.tradeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text(TradeMessages.tribunalTitle),
        leading: IconButton(
          tooltip: 'Zurück',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.leagueFeed(widget.leagueId));
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(tradeTribunalProvider(widget.tradeId));
            try {
              await ref.read(tradeTribunalProvider(widget.tradeId).future);
            } on Object {
              // Fehler steckt im AsyncValue.
            }
          },
          child: tribunalAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => TradeErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(tradeTribunalProvider(widget.tradeId)),
            ),
            data: (tribunal) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _syncSelectionFrom(tribunal);
              });
              return _TribunalBody(
                tribunal: tribunal,
                selectedWinnerManagerId: _selectedWinnerManagerId,
                fairSelected: _fairSelected,
                commentController: _commentController,
                isSubmitting: _isSubmitting,
                onSelectSide: (id) {
                  setState(() {
                    _fairSelected = false;
                    _selectedWinnerManagerId = id;
                  });
                },
                onSelectFair: () {
                  setState(() {
                    _fairSelected = true;
                    _selectedWinnerManagerId = null;
                  });
                },
                onSubmit: () => _submit(tribunal),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TribunalBody extends StatelessWidget {
  const _TribunalBody({
    required this.tribunal,
    required this.selectedWinnerManagerId,
    required this.fairSelected,
    required this.commentController,
    required this.isSubmitting,
    required this.onSelectSide,
    required this.onSelectFair,
    required this.onSubmit,
  });

  final TradeTribunal tribunal;
  final String? selectedWinnerManagerId;
  final bool fairSelected;
  final TextEditingController commentController;
  final bool isSubmitting;
  final ValueChanged<String> onSelectSide;
  final VoidCallback onSelectFair;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          _headline(tribunal),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          TradeMessages.tribunalSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (tribunal.note != null && tribunal.note!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            tribunal.note!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 20),
        TribunalBlindSides(sides: tribunal.sides),
        const SizedBox(height: 24),
        TribunalVotePanel(
          sides: tribunal.sides,
          selectedWinnerManagerId: selectedWinnerManagerId,
          fairSelected: fairSelected,
          commentController: commentController,
          hasVoted: tribunal.hasVoted,
          savedWinnerManagerId: tribunal.myWinnerManagerId,
          savedFair: tribunal.myVoteIsFair,
          isSubmitting: isSubmitting,
          onSelectSide: onSelectSide,
          onSelectFair: onSelectFair,
          onSubmit: onSubmit,
        ),
        const SizedBox(height: 24),
        if (tribunal.hasVoted)
          TribunalResultsBars(
            options: tribunal.breakdown,
            totalVotes: tribunal.totalVotes,
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.visibility_off_outlined,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      TradeMessages.resultsLocked,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 28),
        Divider(color: scheme.outlineVariant),
        const SizedBox(height: 8),
        TribunalResolutionSection(
          unlocked: tribunal.hasVoted,
          sides: tribunal.evaluation,
        ),
      ],
    );
  }

  static String _headline(TradeTribunal tribunal) {
    final parts = <String>[];
    if (tribunal.week != null) {
      parts.add('Woche ${tribunal.week}');
    }
    if (tribunal.executedAt != null) {
      final d = tribunal.executedAt!;
      parts.add(
        '${d.day.toString().padLeft(2, '0')}.'
        '${d.month.toString().padLeft(2, '0')}.'
        '${d.year}',
      );
    }
    if (parts.isEmpty) return 'Trade';
    return parts.join(' · ');
  }
}
