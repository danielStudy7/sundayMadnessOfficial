import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/league_card.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/league_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Übersicht der Ligen, in denen der eingeloggte User Mitglied ist.
class LeaguesPage extends ConsumerWidget {
  const LeaguesPage({super.key});

  static const String routePath = AppRoutes.leagues;
  static const String routeName = 'leagues';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaguesAsync = ref.watch(myLeaguesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ligen'),
        actions: [
          IconButton(
            tooltip: 'Einladung einlösen',
            onPressed: () => context.push(AppRoutes.joinLeague),
            icon: const Icon(Icons.mail_outline),
          ),
          const AccountMenuButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createLeague),
        icon: const Icon(Icons.add),
        label: const Text('Liga erstellen'),
      ),
      body: SafeArea(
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
        final twoCol = AppBreakpoints.isMediumOrUp(constraints.maxWidth);
        final padding = EdgeInsets.fromLTRB(
          twoCol ? 24 : 16,
          16,
          twoCol ? 24 : 16,
          8,
        );

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: padding,
              sliver: twoCol
                  ? SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 156,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _leagueCard(context, index),
                        childCount: memberships.length,
                      ),
                    )
                  : SliverList.separated(
                      itemCount: memberships.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _leagueCard(context, index),
                    ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 88),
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
      onOpen: () => context.go(
        AppRoutes.leagueFeed(membership.league.id),
      ),
      onOpenMembers: () => context.push(
        AppRoutes.leagueMembers(membership.league.id),
      ),
    );
  }
}

class _EmptyLeaguesView extends StatelessWidget {
  const _EmptyLeaguesView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 96),
      children: [
        Icon(
          Icons.sports_football_outlined,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Noch keine Liga',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Erstelle eine eigene Liga oder tritt mit einem Einladungscode '
          'einer bestehenden Liga bei.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: () => context.push(AppRoutes.createLeague),
          icon: const Icon(Icons.add),
          label: const Text('Liga erstellen'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.joinLeague),
          icon: const Icon(Icons.mail_outline),
          label: const Text('Einladung einlösen'),
        ),
        const AppCreditsFooter(),
      ],
    );
  }
}
