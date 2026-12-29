import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/league_card.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/league_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';
import 'package:sunday_madness_official/shared/widgets/app_empty_state.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';
import 'package:sunday_madness_official/shared/widgets/hub_page_layout.dart';

/// Übersicht der Ligen, in denen der eingeloggte User Mitglied ist.
class LeaguesPage extends ConsumerWidget {
  const LeaguesPage({super.key});

  static const String routePath = AppRoutes.leagues;
  static const String routeName = 'leagues';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaguesAsync = ref.watch(myLeaguesProvider);

    return HubPageLayout(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Ligen', style: AppTypography.pageTitle(context)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.joinLeague),
                child: const Text('Einladung einlösen'),
              ),
              FilledButton(
                onPressed: () => context.push(AppRoutes.createLeague),
                child: const Text('Liga erstellen'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(myLeaguesProvider);
                try {
                  await ref.read(myLeaguesProvider.future);
                } on Object {
                  // Der Fehler steckt bereits im AsyncValue und wird unten gezeigt.
                }
              },
              child: leaguesAsync.when(
                loading: () => const AppLoadingView(),
                error: (error, _) => LeagueErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(myLeaguesProvider),
                ),
                data: (memberships) => memberships.isEmpty
                    ? const _EmptyLeaguesView()
                    : _LeaguesList(memberships: memberships),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaguesList extends StatelessWidget {
  const _LeaguesList({required this.memberships});

  final List<LeagueMembership> memberships;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = AppBreakpoints.isExpanded(
          MediaQuery.sizeOf(context).width,
        );

        return CustomScrollView(
          slivers: [
            if (twoCol)
              SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 380,
                  mainAxisExtent: 168,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _leagueCard(context, index),
                  childCount: memberships.length,
                ),
              )
            else
              SliverList.separated(
                itemCount: memberships.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _leagueCard(context, index),
              ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: AppCreditsFooter(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _leagueCard(BuildContext context, int index) {
    final membership = memberships[index];
    return LeagueCard(
      membership: membership,
      onOpen: () => context.go(AppRoutes.leagueFeed(membership.league.id)),
      onOpenMembers: () =>
          context.push(AppRoutes.leagueMembers(membership.league.id)),
    );
  }
}

class _EmptyLeaguesView extends StatelessWidget {
  const _EmptyLeaguesView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        AppEmptyState(
          title: 'Noch keine Liga',
          body:
              'Erstelle eine eigene Liga oder tritt mit einem Einladungscode '
              'einer bestehenden Liga bei.',
          actions: [
            FilledButton(
              onPressed: () => context.push(AppRoutes.createLeague),
              child: const Text('Liga erstellen'),
            ),
            OutlinedButton(
              onPressed: () => context.push(AppRoutes.joinLeague),
              child: const Text('Einlösen'),
            ),
          ],
        ),
        const AppCreditsFooter(),
      ],
    );
  }
}
