import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/feed/presentation/providers/feed_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_comments_sheet.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_composer_sheet.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_empty_state.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_error_view.dart';
import 'package:sunday_madness_official/features/feed/presentation/widgets/feed_item_card.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Instagram-artiger Liga-Feed — Startscreen einer Liga.
class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({required this.leagueId, super.key});

  static const String routeName = 'league-feed';

  final String leagueId;

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 420) {
      ref.read(feedControllerProvider(widget.leagueId).notifier).loadMore();
    }
  }

  Future<void> _refresh() async {
    await ref.read(feedControllerProvider(widget.leagueId).notifier).refresh();
  }

  Future<void> _compose() async {
    final posted = await FeedComposerSheet.show(
      context,
      leagueId: widget.leagueId,
    );
    if (posted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(FeedMessages.postSuccess)),
      );
    }
  }

  Future<void> _toggleReaction(String feedItemId, String emoji) async {
    try {
      await ref
          .read(feedControllerProvider(widget.leagueId).notifier)
          .toggleReaction(feedItemId: feedItemId, emoji: emoji);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(FeedMessages.reactionError)),
      );
    }
  }

  void _openComments(String feedItemId, String title) {
    FeedCommentsSheet.show(
      context,
      leagueId: widget.leagueId,
      feedItemId: feedItemId,
      title: title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(feedControllerProvider(widget.leagueId));
    final leagueAsync = ref.watch(leagueProvider(widget.leagueId));
    final title = leagueAsync.maybeWhen(
      data: (league) => league.name,
      orElse: () => FeedMessages.pageTitle,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          tooltip: 'Zu den Ligen',
          onPressed: () => context.go(AppRoutes.leagues),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: 'Dashboard',
            onPressed: () =>
                context.push(AppRoutes.leagueDashboard(widget.leagueId)),
            icon: const Icon(Icons.dashboard_outlined),
          ),
          IconButton(
            tooltip: 'Mitglieder',
            onPressed: () =>
                context.push(AppRoutes.leagueMembers(widget.leagueId)),
            icon: const Icon(Icons.group_outlined),
          ),
          IconButton(
            tooltip: 'Statistiken',
            onPressed: () =>
                context.push(AppRoutes.leagueStats(widget.leagueId)),
            icon: const Icon(Icons.bar_chart_outlined),
          ),
          IconButton(
            tooltip: 'Trades',
            onPressed: () =>
                context.push(AppRoutes.leagueTrades(widget.leagueId)),
            icon: const Icon(Icons.swap_horiz),
          ),
          const AccountMenuButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _compose,
        icon: const Icon(Icons.edit_outlined),
        label: const Text(FeedMessages.composeSubmit),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: feedAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => FeedErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(feedControllerProvider(widget.leagueId)),
            ),
            data: (page) {
              if (page.items.isEmpty) {
                return const FeedEmptyState();
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final wide =
                      AppBreakpoints.isMediumOrUp(constraints.maxWidth);
                  final padding = EdgeInsets.fromLTRB(
                    wide ? 24 : 16,
                    12,
                    wide ? 24 : 16,
                    96,
                  );

                  final list = ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: padding,
                    itemCount: page.items.length + (page.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index >= page.items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: AppLoadingIndicator.small()),
                        );
                      }

                      final entry = page.items[index];
                      final myEmojis =
                          page.myReactions[entry.id] ?? const <String>{};

                      return FeedItemCard(
                        entry: entry,
                        myEmojis: myEmojis,
                        onToggleReaction: (emoji) =>
                            _toggleReaction(entry.id, emoji),
                        onOpenComments: () =>
                            _openComments(entry.id, entry.title),
                        onVoteTrade: () {
                          final tradeId = entry.ref_id;
                          if (tradeId == null || tradeId.isEmpty) {
                            context.push(
                              AppRoutes.leagueTrades(widget.leagueId),
                            );
                            return;
                          }
                          context.push(
                            AppRoutes.leagueTradeTribunal(
                              widget.leagueId,
                              tradeId,
                            ),
                          );
                        },
                      );
                    },
                  );

                  if (!wide) return list;

                  return Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: list,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
