import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/finalize_matchup_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/create_spieltag_sheet.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/finalize_matchup_dialog.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/cast_pickem_pick_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_deadline_suggestions.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_open_matchup.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_season_option.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/upsert_pickem_week_config_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_empty_state.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_error_view.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_league_settings_sheet.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_matchup_tile.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_progress_banner.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_standings_table.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_week_results.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_week_settings_sheet.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Wochentipps: Spieltage tippen, Fristen, Auswertung und Admin-Abschluss.
class PickemPage extends ConsumerStatefulWidget {
  const PickemPage({required this.leagueId, super.key});

  static const String routeName = 'league-pickem';

  final String leagueId;

  @override
  ConsumerState<PickemPage> createState() => _PickemPageState();
}

class _PickemPageState extends ConsumerState<PickemPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _savingMatchupIds = <String>{};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leagueId = widget.leagueId;
    final seasonsAsync = ref.watch(pickemSeasonsProvider(leagueId));
    final canManage = _canManage(ref, leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(PickemMessages.title),
        leading: IconButton(
          tooltip: 'Zum Feed',
          onPressed: () => context.go(AppRoutes.leagueFeed(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          if (canManage)
            IconButton(
              tooltip: PickemMessages.settingsTitle,
              onPressed: () => _openLeagueSettings(leagueId),
              icon: const Icon(Icons.schedule_outlined),
            ),
          const AccountMenuButton(),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: PickemMessages.tabTips),
            Tab(text: PickemMessages.tabStandings),
          ],
        ),
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: _openCreateSpieltag,
              icon: const Icon(Icons.event_available_outlined),
              label: const Text(PickemMessages.createSpieltag),
            )
          : null,
      body: SafeArea(
        child: seasonsAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => PickemErrorView(
            error: error,
            onRetry: () => ref.invalidate(pickemSeasonsProvider(leagueId)),
          ),
          data: (seasons) {
            if (seasons.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: PickemEmptyState(
                  icon: Icons.calendar_month_outlined,
                  title: 'Keine Saisons',
                  body:
                      'Importiere oder erstelle zuerst eine Saison, '
                      'bevor Wochentipps verfügbar sind.',
                ),
              );
            }

            final seasonId = ref
                    .watch(effectivePickemSeasonIdProvider(leagueId))
                    .valueOrNull ??
                seasons.first.id;
            final selected = seasons.firstWhere(
              (s) => s.id == seasonId,
              orElse: () => seasons.first,
            );

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _SeasonSelector(
                    seasons: seasons,
                    selected: selected,
                    onSelected: (id) {
                      ref
                          .read(selectedSeasonIdProvider(leagueId).notifier)
                          .state = id;
                      ref
                          .read(selectedPickemWeekProvider(leagueId).notifier)
                          .state = null;
                    },
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      _TipsTab(
                        leagueId: leagueId,
                        seasonId: selected.id,
                        canManage: canManage,
                        savingMatchupIds: _savingMatchupIds,
                        onPick: _castPick,
                        onEnterResult: _enterResult,
                        onEditWeekDeadlines: _openWeekSettings,
                        onCloseSpieltag: _closeSpieltag,
                      ),
                      _StandingsTab(seasonId: selected.id),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openLeagueSettings(String leagueId) async {
    final settings =
        await ref.read(pickemLeagueSettingsProvider(leagueId).future);
    if (!mounted) {
      return;
    }
    final saved = await PickemLeagueSettingsSheet.show(
      context,
      leagueId: leagueId,
      settings: settings,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(PickemMessages.settingsSaved)),
      );
    }
  }

  Future<void> _openWeekSettings({
    required String seasonId,
    required int week,
    PickemWeekConfig? config,
  }) async {
    final settings = await ref
        .read(pickemLeagueSettingsProvider(widget.leagueId).future);
    if (!mounted) {
      return;
    }
    final saved = await PickemWeekSettingsSheet.show(
      context,
      seasonId: seasonId,
      week: week,
      settings: settings,
      config: config,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(PickemMessages.weekSettingsSaved)),
      );
    }
  }

  Future<void> _closeSpieltag({
    required String seasonId,
    required int week,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(PickemMessages.closeSpieltag),
        content: Text(
          '${PickemMessages.weekLabel(week)} jetzt abschließen? '
          'Tipps sind danach nicht mehr änderbar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(PickemMessages.closeSpieltag),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(pickemRepositoryProvider).closeSpieltag(
            seasonId: seasonId,
            week: week,
          );
      ref.invalidate(pickemWeeksProvider(seasonId));
      ref.invalidate(
        pickemWeekMatchupsProvider((seasonId: seasonId, week: week)),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(PickemMessages.spieltagClosed)),
        );
      }
    } on PickemFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PickemMessages.forFailure(failure))),
        );
      }
    }
  }

  Future<void> _castPick(PickemOpenMatchup matchup, String winnerId) async {
    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kein Manager-Profil gefunden. Tritt zuerst einer Liga bei.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _savingMatchupIds.add(matchup.matchupId));
    try {
      await ref.read(pickemRepositoryProvider).castPick(
            CastPickemPickInput(
              matchupId: matchup.matchupId,
              managerId: managerId,
              predictedWinnerId: winnerId,
            ),
          );
      ref.invalidate(
        pickemWeekMatchupsProvider((
          seasonId: matchup.seasonId,
          week: matchup.week,
        )),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(PickemMessages.pickSaved)),
        );
      }
    } on PickemFailure catch (failure) {
      ref.invalidate(
        pickemWeekMatchupsProvider((
          seasonId: matchup.seasonId,
          week: matchup.week,
        )),
      );
      ref.invalidate(pickemWeeksProvider(matchup.seasonId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PickemMessages.forFailure(failure))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingMatchupIds.remove(matchup.matchupId));
      }
    }
  }

  Future<void> _enterResult(PickemOpenMatchup open) async {
    final matchup = SpieltagMatchup(
      id: open.matchupId,
      seasonId: open.seasonId,
      leagueId: open.leagueId,
      week: open.week,
      homeManagerId: open.homeManagerId,
      homeName: open.homeName,
      awayManagerId: open.awayManagerId,
      awayName: open.awayName,
      homePoints: open.homePoints,
      awayPoints: open.awayPoints,
      isFinal: open.isFinal,
      isPlayoff: false,
      isConsolation: false,
    );

    final scores = await FinalizeMatchupDialog.show(
      context,
      matchup: matchup,
    );
    if (scores == null) {
      return;
    }

    try {
      await ref.read(matchupsRepositoryProvider).finalizeMatchup(
            FinalizeMatchupInput(
              matchupId: open.matchupId,
              homePoints: scores.home,
              awayPoints: scores.away,
            ),
          );
      ref.invalidate(
        pickemWeekMatchupsProvider((
          seasonId: open.seasonId,
          week: open.week,
        )),
      );
      ref.invalidate(pickemWeeksProvider(open.seasonId));
      ref.invalidate(pickemStandingsProvider(open.seasonId));
      ref.invalidate(pickemMyResultsProvider(open.seasonId));
      ref.invalidate(spieltagMatchupsProvider);
      ref.invalidate(matchupWeeksProvider(open.seasonId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(PickemMessages.resultSaved)),
        );
      }
    } on MatchupFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(MatchupMessages.forFailure(failure))),
        );
      }
    }
  }

  Future<void> _openCreateSpieltag() async {
    final seasonId =
        ref.read(effectivePickemSeasonIdProvider(widget.leagueId)).valueOrNull;
    if (seasonId == null) {
      return;
    }

    final weeks =
        await ref.read(pickemWeeksProvider(seasonId).future);
    final existingWeekNumbers = [for (final w in weeks) w.week];
    final nextWeek =
        existingWeekNumbers.isEmpty ? 1 : existingWeekNumbers.last + 1;

    if (!mounted) {
      return;
    }

    final created = await CreateSpieltagSheet.show(
      context,
      seasonId: seasonId,
      initialWeek: nextWeek,
      existingWeeks: existingWeekNumbers,
    );

    if (created != true || !mounted) {
      return;
    }

    ref.invalidate(pickemWeeksProvider(seasonId));
    ref.invalidate(matchupWeeksProvider(seasonId));
    ref.invalidate(spieltagMatchupsProvider);

    // Fristen aus Liga-Standard für neue Spieltage ohne Config setzen.
    PickemLeagueSettings settings;
    try {
      settings = await ref
          .read(pickemLeagueSettingsProvider(widget.leagueId).future);
    } on Object {
      settings = const PickemLeagueSettings(
        leagueId: '',
        pickDeadlineDow: 4,
        pickDeadlineHour: 23,
        pickDeadlineMinute: 59,
        closeDow: 2,
        closeHour: 9,
        closeMinute: 0,
      );
    }

    try {
      final createdWeeks =
          await ref.read(pickemWeeksProvider(seasonId).future);
      final pickDeadline =
          PickemDeadlineSuggestions.suggestPickDeadline(settings);
      final closesAt = PickemDeadlineSuggestions.suggestCloseAt(
        settings,
        after: pickDeadline,
      );

      for (final week in createdWeeks) {
        if (existingWeekNumbers.contains(week.week)) {
          continue;
        }
        if (week.pickDeadlineAt != null || week.closesAt != null) {
          continue;
        }
        await ref.read(pickemRepositoryProvider).upsertWeekConfig(
              UpsertPickemWeekConfigInput(
                seasonId: seasonId,
                week: week.week,
                pickDeadlineAt: pickDeadline,
                closesAt: closesAt,
              ),
            );
        ref.read(selectedPickemWeekProvider(widget.leagueId).notifier).state =
            week.week;
      }
      ref.invalidate(pickemWeeksProvider(seasonId));
    } on Object {
      // Spieltag existiert trotzdem — Fristen können nachgezogen werden.
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(MatchupMessages.spieltagCreated)),
      );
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

class _SeasonSelector extends StatelessWidget {
  const _SeasonSelector({
    required this.seasons,
    required this.selected,
    required this.onSelected,
  });

  final List<PickemSeasonOption> seasons;
  final PickemSeasonOption selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // ignore: deprecated_member_use
      value: selected.id,
      decoration: const InputDecoration(
        labelText: 'Saison',
        border: OutlineInputBorder(),
        isDense: true,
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
          onSelected(id);
        }
      },
    );
  }
}

class _TipsTab extends ConsumerWidget {
  const _TipsTab({
    required this.leagueId,
    required this.seasonId,
    required this.canManage,
    required this.savingMatchupIds,
    required this.onPick,
    required this.onEnterResult,
    required this.onEditWeekDeadlines,
    required this.onCloseSpieltag,
  });

  final String leagueId;
  final String seasonId;
  final bool canManage;
  final Set<String> savingMatchupIds;
  final void Function(PickemOpenMatchup matchup, String winnerId) onPick;
  final ValueChanged<PickemOpenMatchup> onEnterResult;
  final Future<void> Function({
    required String seasonId,
    required int week,
    PickemWeekConfig? config,
  }) onEditWeekDeadlines;
  final Future<void> Function({
    required String seasonId,
    required int week,
  }) onCloseSpieltag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeksAsync = ref.watch(pickemWeeksProvider(seasonId));
    final weekAsync = ref.watch(effectivePickemWeekProvider(leagueId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(pickemWeeksProvider(seasonId));
        final week = ref.read(effectivePickemWeekProvider(leagueId)).valueOrNull;
        if (week != null) {
          ref.invalidate(
            pickemWeekMatchupsProvider((seasonId: seasonId, week: week)),
          );
        }
        try {
          await ref.read(pickemWeeksProvider(seasonId).future);
        } on Object {
          // Fehler steckt im AsyncValue.
        }
      },
      child: weeksAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.5,
              child: PickemErrorView(
                error: error,
                onRetry: () => ref.invalidate(pickemWeeksProvider(seasonId)),
              ),
            ),
          ],
        ),
        data: (weeks) {
          if (weeks.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                PickemEmptyState(
                  icon: Icons.sports_football_outlined,
                  title: 'Keine Spieltage',
                  body: canManage
                      ? 'Lege einen Spieltag an, damit die Liga tippen kann.'
                      : 'Sobald ein Admin Duelle anlegt, erscheinen sie hier.',
                ),
              ],
            );
          }

          final week = weekAsync.valueOrNull ?? weeks.first.week;
          final config = weeks.firstWhere(
            (w) => w.week == week,
            orElse: () => weeks.first,
          );

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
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
                          label: Text('${w.week}'),
                          selected: w.week == week,
                          onSelected: (_) {
                            ref
                                .read(
                                  selectedPickemWeekProvider(leagueId).notifier,
                                )
                                .state = w.week;
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _WeekStatusCard(
                config: config,
                canManage: canManage,
                onEditDeadlines: () => onEditWeekDeadlines(
                  seasonId: seasonId,
                  week: week,
                  config: config,
                ),
                onClose: config.isClosed
                    ? null
                    : () => onCloseSpieltag(seasonId: seasonId, week: week),
              ),
              const SizedBox(height: 16),
              _WeekMatchupsList(
                seasonId: seasonId,
                week: week,
                canManage: canManage,
                savingMatchupIds: savingMatchupIds,
                picksLocked: config.picksLocked,
                onPick: onPick,
                onEnterResult: onEnterResult,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekStatusCard extends StatelessWidget {
  const _WeekStatusCard({
    required this.config,
    required this.canManage,
    required this.onEditDeadlines,
    required this.onClose,
  });

  final PickemWeekConfig config;
  final bool canManage;
  final VoidCallback onEditDeadlines;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locked = config.picksLocked;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    PickemMessages.weekLabel(config.week),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    config.isClosed
                        ? 'Abgeschlossen'
                        : (locked ? 'Tipps gesperrt' : 'Tipps offen'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${PickemMessages.pickDeadlineLabel}: '
              '${PickemMessages.formatDateTime(config.pickDeadlineAt)}',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              '${PickemMessages.closeAtLabel}: '
              '${PickemMessages.formatDateTime(config.closesAt)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              locked
                  ? PickemMessages.tipsLockedHint
                  : PickemMessages.tipsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (canManage) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: onEditDeadlines,
                    icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                    label: const Text('Fristen'),
                  ),
                  if (onClose != null)
                    TextButton.icon(
                      onPressed: onClose,
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: const Text(PickemMessages.closeSpieltag),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekMatchupsList extends ConsumerWidget {
  const _WeekMatchupsList({
    required this.seasonId,
    required this.week,
    required this.canManage,
    required this.savingMatchupIds,
    required this.picksLocked,
    required this.onPick,
    required this.onEnterResult,
  });

  final String seasonId;
  final int week;
  final bool canManage;
  final Set<String> savingMatchupIds;
  final bool picksLocked;
  final void Function(PickemOpenMatchup matchup, String winnerId) onPick;
  final ValueChanged<PickemOpenMatchup> onEnterResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (seasonId: seasonId, week: week);
    final matchupsAsync = ref.watch(pickemWeekMatchupsProvider(query));

    return matchupsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: AppLoadingIndicator()),
      ),
      error: (error, _) => PickemErrorView(
        error: error,
        onRetry: () => ref.invalidate(pickemWeekMatchupsProvider(query)),
      ),
      data: (matchups) {
        if (matchups.isEmpty) {
          return const PickemEmptyState(
            icon: Icons.sports_kabaddi_outlined,
            title: 'Keine Matchups',
            body: 'Dieser Spieltag hat noch keine Paarungen.',
          );
        }

        final picked = matchups.where((m) => m.hasPicked).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PickemProgressBanner(picked: picked, total: matchups.length),
            const SizedBox(height: 12),
            for (final matchup in matchups) ...[
              PickemMatchupTile(
                matchup: matchup,
                isSaving: savingMatchupIds.contains(matchup.matchupId),
                onPick: picksLocked || !matchup.picksOpen
                    ? (_) {}
                    : (winnerId) => onPick(matchup, winnerId),
                onEnterResult:
                    canManage && !matchup.isFinal
                        ? () => onEnterResult(matchup)
                        : null,
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _StandingsTab extends ConsumerWidget {
  const _StandingsTab({required this.seasonId});

  final String seasonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standingsAsync = ref.watch(pickemStandingsProvider(seasonId));
    final resultsAsync = ref.watch(pickemMyResultsProvider(seasonId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(pickemStandingsProvider(seasonId));
        ref.invalidate(pickemMyResultsProvider(seasonId));
        try {
          await (
            ref.read(pickemStandingsProvider(seasonId).future),
            ref.read(pickemMyResultsProvider(seasonId).future),
          ).wait;
        } on Object {
          // Fehler steckt im AsyncValue.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Tabelle',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          standingsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: AppLoadingView(),
            ),
            error: (error, _) => PickemErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(pickemStandingsProvider(seasonId)),
            ),
            data: (standings) => PickemStandingsTable(standings: standings),
          ),
          const SizedBox(height: 24),
          Text(
            'Meine Tipps je Woche',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          resultsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: AppLoadingView(),
            ),
            error: (error, _) => PickemErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(pickemMyResultsProvider(seasonId)),
            ),
            data: (results) => PickemWeekResults(results: results),
          ),
        ],
      ),
    );
  }
}
