import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/create_season_sheet.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/season_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Liste aller Liga-Saisons; Owner/Admin können anlegen und öffnen.
class LeagueSeasonsPage extends ConsumerWidget {
  const LeagueSeasonsPage({required this.leagueId, super.key});

  static const String routeName = 'league-seasons';

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsync = ref.watch(leagueSeasonsProvider(leagueId));
    final canManage = _canManage(ref, leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SeasonMessages.title),
        leading: IconButton(
          tooltip: 'Zum Dashboard',
          onPressed: () => context.go(AppRoutes.leagueDashboard(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _createSeason(context, ref),
              icon: const Icon(Icons.add),
              label: const Text(SeasonMessages.createSeasonCta),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(leagueSeasonsProvider(leagueId));
            try {
              await ref.read(leagueSeasonsProvider(leagueId).future);
            } on Object {
              // Fehler steckt im AsyncValue.
            }
          },
          child: seasonsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => SeasonErrorView(
              error: error,
              onRetry: () => ref.invalidate(leagueSeasonsProvider(leagueId)),
            ),
            data: (seasons) {
              if (seasons.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 96),
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      SeasonMessages.emptyTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      SeasonMessages.emptyBody,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                );
              }

              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: seasons.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final season = seasons[index];
                  return _SeasonTile(
                    season: season,
                    onTap: () => context.push(
                      AppRoutes.leagueSeason(leagueId, season.id),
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

  Future<void> _createSeason(BuildContext context, WidgetRef ref) async {
    final seasons =
        ref.read(leagueSeasonsProvider(leagueId)).valueOrNull ?? const [];
    final defaultGames = seasons.isEmpty
        ? 14
        : (seasons.first.regularSeasonGames ?? 14);

    final created = await CreateSeasonSheet.show(
      context,
      leagueId: leagueId,
      defaultGames: defaultGames,
    );
    if (created == null) {
      return;
    }

    invalidateLeagueSeasonCaches(ref, leagueId: leagueId, seasonId: created.id);
    ref.read(selectedSeasonIdProvider(leagueId).notifier).state = created.id;

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(SeasonMessages.created)),
      );
      context.push(AppRoutes.leagueSeason(leagueId, created.id));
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

class _SeasonTile extends StatelessWidget {
  const _SeasonTile({required this.season, required this.onTap});

  final LeagueSeason season;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(
          SeasonMessages.yearBadge(season.year, isComplete: season.isComplete),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          [
            if (season.numTeams != null) '${season.numTeams} Teams',
            if (season.regularSeasonGames != null)
              '${season.regularSeasonGames} Spiele',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
