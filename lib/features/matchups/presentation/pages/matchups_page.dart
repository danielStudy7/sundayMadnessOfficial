import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/presentation/providers/import_providers.dart';
import 'package:sunday_madness_official/features/import/presentation/utils/import_messages.dart';
import 'package:sunday_madness_official/features/import/presentation/widgets/sleeper_year_picker_dialog.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_season_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/create_spieltag_sheet.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_card.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_empty_state.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_error_view.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Matchups je Spieltag mit manueller Anlage und optionalem Sleeper-Sync.
class MatchupsPage extends ConsumerStatefulWidget {
  const MatchupsPage({required this.leagueId, super.key});

  static const String routeName = 'league-matchups';

  final String leagueId;

  @override
  ConsumerState<MatchupsPage> createState() => _MatchupsPageState();
}

class _MatchupsPageState extends ConsumerState<MatchupsPage> {
  var _isSleeperSyncing = false;

  @override
  Widget build(BuildContext context) {
    final leagueId = widget.leagueId;
    final seasonsAsync = ref.watch(matchupSeasonsProvider(leagueId));
    final canManage = _canManage(ref, leagueId);
    final canSleeperSync = _canSleeperSync(ref, leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(MatchupMessages.title),
        leading: IconButton(
          tooltip: 'Zum Feed',
          onPressed: () => context.go(AppRoutes.leagueFeed(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          if (canSleeperSync)
            IconButton(
              tooltip: MatchupMessages.syncSleeper,
              onPressed: _isSleeperSyncing ? null : () => _syncSleeper(leagueId),
              icon: _isSleeperSyncing
                  ? const AppLoadingIndicator.small()
                  : const Icon(Icons.sync),
            ),
          const AccountMenuButton(),
        ],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _openCreate(context, ref),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text(MatchupMessages.createSpieltag),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(matchupSeasonsProvider(leagueId));
            final seasonId =
                ref.read(effectiveMatchupSeasonIdProvider(leagueId)).valueOrNull;
            if (seasonId != null) {
              ref.invalidate(matchupWeeksProvider(seasonId));
              final week =
                  ref.read(effectiveMatchupWeekProvider(leagueId)).valueOrNull;
              if (week != null) {
                ref.invalidate(
                  spieltagMatchupsProvider((seasonId: seasonId, week: week)),
                );
              }
            }
            try {
              await ref.read(matchupSeasonsProvider(leagueId).future);
            } on Object {
              // Fehler steckt im AsyncValue.
            }
          },
          child: seasonsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => MatchupErrorView(
              error: error,
              onRetry: () => ref.invalidate(matchupSeasonsProvider(leagueId)),
            ),
            data: (seasons) {
              if (seasons.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    MatchupEmptyState(
                      icon: Icons.calendar_month_outlined,
                      title: 'Keine Saisons',
                      body:
                          'Lege zuerst eine Saison an, bevor du Spieltage '
                          'erstellen kannst.',
                      actionLabel:
                          canManage ? SeasonMessages.createSeasonCta : null,
                      onAction: canManage
                          ? () => context.push(
                                AppRoutes.leagueSeasons(leagueId),
                              )
                          : null,
                    ),
                  ],
                );
              }

              final seasonId = ref
                      .watch(effectiveMatchupSeasonIdProvider(leagueId))
                      .valueOrNull ??
                  seasons.first.id;
              final selected = seasons.firstWhere(
                (s) => s.id == seasonId,
                orElse: () => seasons.first,
              );

              return _MatchupsBody(
                leagueId: leagueId,
                seasons: seasons,
                selected: selected,
                canManage: canManage,
                onSeasonSelected: (id) {
                  ref.read(selectedSeasonIdProvider(leagueId).notifier).state =
                      id;
                  ref.read(selectedMatchupWeekProvider(leagueId).notifier).state =
                      null;
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _syncSleeper(String leagueId) async {
    final years = await SleeperYearPickerDialog.show(
      context,
      leagueId: leagueId,
    );
    if (years == null || years.isEmpty || !mounted) {
      return;
    }

    setState(() => _isSleeperSyncing = true);
    try {
      final result =
          await ref.read(sleeperImportRepositoryProvider).syncFromSleeper(
                leagueId: leagueId,
                years: years,
              );
      ref.invalidate(matchupSeasonsProvider(leagueId));
      final seasonId =
          ref.read(effectiveMatchupSeasonIdProvider(leagueId)).valueOrNull;
      if (seasonId != null) {
        ref.invalidate(matchupWeeksProvider(seasonId));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ImportMessages.sleeperSuccess(
                seasonCount: result.seasonCount,
                matchupCount: result.matchupCount,
                managerCount: result.managerCount,
                tradeCount: result.tradeCount,
              ),
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        final message = error is ImportFailure
            ? ImportMessages.forFailure(error)
            : error.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSleeperSyncing = false);
      }
    }
  }

  Future<void> _openCreate(BuildContext context, WidgetRef ref) async {
    final seasons =
        ref.read(matchupSeasonsProvider(widget.leagueId)).valueOrNull ??
            const [];
    if (seasons.isEmpty) {
      if (_canManage(ref, widget.leagueId)) {
        context.push(AppRoutes.leagueSeasons(widget.leagueId));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keine Saison zum Anlegen vorhanden.')),
      );
      return;
    }
    final seasonId = ref
            .read(effectiveMatchupSeasonIdProvider(widget.leagueId))
            .valueOrNull ??
        seasons.first.id;
    final season = seasons.firstWhere(
      (s) => s.id == seasonId,
      orElse: () => seasons.first,
    );
    final weeks =
        ref.read(matchupWeeksProvider(season.id)).valueOrNull ?? const <int>[];
    final managers =
        ref.read(matchupSeasonManagersProvider(season.id)).valueOrNull;
    if (managers != null && managers.length < 2) {
      if (_canManage(ref, widget.leagueId)) {
        context.push(AppRoutes.leagueSeason(widget.leagueId, season.id));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mindestens zwei Teilnehmer werden benötigt.'),
        ),
      );
      return;
    }
    final week = ref
            .read(effectiveMatchupWeekProvider(widget.leagueId))
            .valueOrNull ??
        1;

    final created = await CreateSpieltagSheet.show(
      context,
      seasonId: season.id,
      initialWeek: week,
      existingWeeks: weeks,
    );
    if (created == true) {
      ref.invalidate(matchupWeeksProvider(season.id));
      ref.invalidate(spieltagMatchupsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(MatchupMessages.spieltagCreated)),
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

  static bool _canSleeperSync(WidgetRef ref, String leagueId) {
    if (!_canManage(ref, leagueId)) {
      return false;
    }
    final memberships = ref.watch(myLeaguesProvider).asData?.value;
    if (memberships == null) {
      return false;
    }
    for (final membership in memberships) {
      if (membership.league.id == leagueId) {
        final league = membership.league;
        return league.platform == LeaguePlatform.sleeper &&
            (league.externalId?.isNotEmpty ?? false);
      }
    }
    return false;
  }
}

class _MatchupsBody extends ConsumerWidget {
  const _MatchupsBody({
    required this.leagueId,
    required this.seasons,
    required this.selected,
    required this.canManage,
    required this.onSeasonSelected,
  });

  final String leagueId;
  final List<MatchupSeasonOption> seasons;
  final MatchupSeasonOption selected;
  final bool canManage;
  final ValueChanged<String> onSeasonSelected;

  Future<void> _deleteSpieltag(
    BuildContext context,
    WidgetRef ref,
    int week,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${MatchupMessages.weekLabel(week)} löschen?'),
          content: const Text(
            'Alle Matchups dieses Spieltags werden unwiderruflich entfernt.',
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
    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(matchupsRepositoryProvider).deleteSpieltag(
            seasonId: selected.id,
            week: week,
          );
      ref.invalidate(matchupWeeksProvider(selected.id));
      ref.invalidate(spieltagMatchupsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(MatchupMessages.spieltagDeleted)),
        );
      }
    } on MatchupFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(MatchupMessages.forFailure(failure))),
        );
      }
    }
  }

  Future<void> _editSpieltag(
    BuildContext context,
    WidgetRef ref,
    int week,
    List<SpieltagMatchup> matchups,
  ) async {
    final weeks =
        ref.read(matchupWeeksProvider(selected.id)).valueOrNull ?? const <int>[];
    final updated = await CreateSpieltagSheet.show(
      context,
      seasonId: selected.id,
      initialWeek: week,
      existingWeeks: weeks,
      existingMatchups: matchups,
    );
    if (updated == true) {
      ref.invalidate(matchupWeeksProvider(selected.id));
      ref.invalidate(
        spieltagMatchupsProvider((seasonId: selected.id, week: week)),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(MatchupMessages.spieltagUpdated)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeksAsync = ref.watch(matchupWeeksProvider(selected.id));
    final weekAsync = ref.watch(effectiveMatchupWeekProvider(leagueId));

    return weeksAsync.when(
      loading: () => const AppLoadingView(),
      error: (error, _) => MatchupErrorView(
        error: error,
        onRetry: () => ref.invalidate(matchupWeeksProvider(selected.id)),
      ),
      data: (weeks) {
        final week = weekAsync.valueOrNull ??
            (weeks.isNotEmpty ? weeks.first : 1);
        final matchupsAsync = ref.watch(
          spieltagMatchupsProvider((seasonId: selected.id, week: week)),
        );

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            DropdownButtonFormField<String>(
              value: selected.id,
              decoration: const InputDecoration(
                labelText: 'Saison',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final season in seasons)
                  DropdownMenuItem(
                    value: season.id,
                    child: Text('${season.year}'),
                  ),
              ],
              onChanged: (id) {
                if (id != null) {
                  onSeasonSelected(id);
                }
              },
            ),
            const SizedBox(height: 16),
            _ParticipantsHint(
              leagueId: leagueId,
              seasonId: selected.id,
              canManage: canManage,
            ),
            const SizedBox(height: 8),
            if (weeks.isEmpty)
              const MatchupEmptyState(
                icon: Icons.sports_football_outlined,
                title: 'Keine Spieltage',
                body:
                    'Lege einen Spieltag manuell an oder synchronisiere '
                    'Matchups von Sleeper.',
              )
            else ...[
              Text(
                'Spieltag',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final w in weeks)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$w'),
                          selected: w == week,
                          onSelected: (_) {
                            ref
                                .read(
                                  selectedMatchupWeekProvider(leagueId).notifier,
                                )
                                .state = w;
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      MatchupMessages.weekLabel(week),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (canManage) ...[
                    IconButton(
                      tooltip: MatchupMessages.editSpieltagTitle,
                      onPressed: () {
                        final matchups = matchupsAsync.valueOrNull ?? const [];
                        if (matchups.isEmpty) {
                          return;
                        }
                        _editSpieltag(context, ref, week, matchups);
                      },
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Spieltag löschen',
                      onPressed: () => _deleteSpieltag(context, ref, week),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              matchupsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: AppLoadingIndicator()),
                ),
                error: (error, _) => MatchupErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(
                    spieltagMatchupsProvider(
                      (seasonId: selected.id, week: week),
                    ),
                  ),
                ),
                data: (matchups) {
                  if (matchups.isEmpty) {
                    return const MatchupEmptyState(
                      icon: Icons.sports_kabaddi_outlined,
                      title: 'Keine Matchups',
                      body: 'Dieser Spieltag hat noch keine Paarungen.',
                    );
                  }
                  return Column(
                    children: [
                      for (final matchup in matchups)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: MatchupCard(
                            matchup: matchup,
                            onTap: () => context.go(
                              AppRoutes.leagueMatchup(
                                leagueId,
                                matchup.id,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ParticipantsHint extends ConsumerWidget {
  const _ParticipantsHint({
    required this.leagueId,
    required this.seasonId,
    required this.canManage,
  });

  final String leagueId;
  final String seasonId;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final managersAsync = ref.watch(matchupSeasonManagersProvider(seasonId));
    final managers = managersAsync.valueOrNull;
    if (managers == null || managers.length >= 2) {
      return const SizedBox.shrink();
    }
    return MatchupEmptyState(
      icon: Icons.group_outlined,
      title: 'Zu wenige Teilnehmer',
      body:
          'Für Spieltage braucht die Saison mindestens zwei Manager. '
          'Lege sie in den Saison-Stammdaten an.',
      actionLabel: canManage ? SeasonMessages.addParticipantsCta : null,
      onAction: canManage
          ? () => context.push(AppRoutes.leagueSeason(leagueId, seasonId))
          : null,
    );
  }
}

