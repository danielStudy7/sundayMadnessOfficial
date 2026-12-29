import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/shared/widgets/app_empty_state.dart';
import 'package:sunday_madness_official/shared/widgets/app_page_header.dart';
import 'package:sunday_madness_official/shared/widgets/league_page_layout.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_season.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/league_dashboard.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/widgets/dashboard_error_view.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/widgets/highlight_card.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/widgets/standings_table.dart';
import 'package:sunday_madness_official/features/import/data/io/read_path_bytes_io.dart'
    if (dart.library.html) 'package:sunday_madness_official/features/import/data/io/read_path_bytes_stub.dart'
    as path_bytes;
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/presentation/providers/import_providers.dart';
import 'package:sunday_madness_official/features/import/presentation/utils/import_messages.dart';
import 'package:sunday_madness_official/features/import/presentation/widgets/sleeper_year_picker_dialog.dart';
import 'package:sunday_madness_official/features/interactions/presentation/providers/interactions_providers.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_access.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/stats/presentation/providers/stats_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';
import 'package:sunday_madness_official/shared/widgets/fact_of_the_day.dart';
import 'package:sunday_madness_official/shared/widgets/rivalry_banner.dart';

/// Liga-Übersicht: All-Time- + Saison-Highlights, Tabelle, Saison-Wechsler.
class LeagueDashboardPage extends ConsumerStatefulWidget {
  const LeagueDashboardPage({required this.leagueId, super.key});

  static const String routeName = 'league-dashboard';

  final String leagueId;

  @override
  ConsumerState<LeagueDashboardPage> createState() =>
      _LeagueDashboardPageState();
}

class _LeagueDashboardPageState extends ConsumerState<LeagueDashboardPage> {
  var _isImporting = false;
  var _isSleeperSyncing = false;

  Future<List<int>?> _readPickedBytes(PlatformFile file) async {
    if (file.bytes != null && file.bytes!.isNotEmpty) {
      return file.bytes;
    }
    if (file.readStream != null) {
      final chunks = <int>[];
      await for (final chunk in file.readStream!) {
        chunks.addAll(chunk);
      }
      if (chunks.isNotEmpty) {
        return chunks;
      }
    }
    final path = file.path;
    if (path != null && path.isNotEmpty) {
      return path_bytes.readPathBytes(path);
    }
    return null;
  }

  Future<void> _importExcel() async {
    if (_isImporting || _isSleeperSyncing) {
      return;
    }

    final pick = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
      withData: true,
    );
    if (pick == null || pick.files.isEmpty) {
      return;
    }

    final bytes = await _readPickedBytes(pick.files.first);
    if (bytes == null || bytes.isEmpty) {
      _showMessage(ImportMessages.forFailure(const ImportInvalidFileFailure()));
      return;
    }

    setState(() => _isImporting = true);
    try {
      final result = await ref
          .read(seasonImportRepositoryProvider)
          .importExcel(leagueId: widget.leagueId, bytes: bytes);

      await _refreshDashboard();
      _showMessage(
        ImportMessages.success(result.seasonCount, result.managerCount),
      );
    } on ImportFailure catch (failure) {
      if (failure is! ImportCancelledFailure) {
        _showMessage(ImportMessages.forFailure(failure));
      }
    } catch (_) {
      _showMessage(ImportMessages.forFailure(const ImportUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  Future<void> _syncSleeper() async {
    if (_isImporting || _isSleeperSyncing) {
      return;
    }

    final years = await SleeperYearPickerDialog.show(
      context,
      leagueId: widget.leagueId,
    );
    if (years == null || years.isEmpty || !mounted) {
      return;
    }

    setState(() => _isSleeperSyncing = true);
    try {
      final result = await ref
          .read(sleeperImportRepositoryProvider)
          .syncFromSleeper(leagueId: widget.leagueId, years: years);

      await _refreshDashboard();
      _showMessage(
        ImportMessages.sleeperSuccess(
          seasonCount: result.seasonCount,
          matchupCount: result.matchupCount,
          managerCount: result.managerCount,
          tradeCount: result.tradeCount,
        ),
      );
    } on ImportFailure catch (failure) {
      _showMessage(ImportMessages.forFailure(failure));
    } catch (_) {
      _showMessage(ImportMessages.forFailure(const ImportUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isSleeperSyncing = false);
      }
    }
  }

  Future<void> _refreshDashboard() async {
    ref.read(selectedSeasonIdProvider(widget.leagueId).notifier).state = null;
    ref.invalidate(dashboardProvider(widget.leagueId));
    ref.invalidate(leagueSeasonsProvider(widget.leagueId));
    ref.invalidate(matchupSeasonsProvider(widget.leagueId));
    ref.invalidate(tradeSeasonsProvider(widget.leagueId));
    ref.invalidate(pickemSeasonsProvider(widget.leagueId));
    ref.invalidate(leagueStatsProvider(widget.leagueId));
    ref.invalidate(rivalryBannerProvider(widget.leagueId));
    ref.invalidate(dailyFactProvider(widget.leagueId));
    try {
      await ref.read(dashboardProvider(widget.leagueId).future);
    } on Object {
      // Fehler steckt im AsyncValue.
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectSeason(String seasonId) {
    final current = ref.read(selectedSeasonIdProvider(widget.leagueId));
    if (current == seasonId) {
      return;
    }
    ref.read(selectedSeasonIdProvider(widget.leagueId).notifier).state =
        seasonId;
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardProvider(widget.leagueId));
    final canImport = _canImport(ref, widget.leagueId);
    final canSleeperSync = _canSleeperSync(ref, widget.leagueId);

    return LeaguePageLayout(
      title: 'Liga',
      actions: [
        if (_isSleeperSyncing || _isImporting)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: AppLoadingIndicator.small()),
          ),
        if (canSleeperSync)
          AppTonalIconButton(
            tooltip: 'Sleeper-Sync',
            icon: Icons.sync,
            onPressed: !_isSleeperSyncing && !_isImporting
                ? _syncSleeper
                : null,
          ),
        if (canImport)
          AppTonalIconButton(
            tooltip: 'Saisons importieren',
            icon: Icons.upload_outlined,
            onPressed: !_isImporting && !_isSleeperSyncing
                ? _importExcel
                : null,
          ),
        AppTonalIconButton(
          tooltip: 'Mitglieder',
          icon: Icons.group_outlined,
          onPressed: () =>
              context.push(AppRoutes.leagueMembers(widget.leagueId)),
        ),
        if (canImport)
          AppTonalIconButton(
            tooltip: SeasonMessages.manageSeasons,
            icon: Icons.calendar_month_outlined,
            onPressed: () =>
                context.push(AppRoutes.leagueSeasons(widget.leagueId)),
          ),
      ],
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider(widget.leagueId));
          ref.invalidate(rivalryBannerProvider(widget.leagueId));
          ref.invalidate(dailyFactProvider(widget.leagueId));
          try {
            await Future.wait([
              ref.read(dashboardProvider(widget.leagueId).future),
              ref.read(rivalryBannerProvider(widget.leagueId).future),
              ref.read(dailyFactProvider(widget.leagueId).future),
            ]);
          } on Object {
            // Fehler steckt im AsyncValue.
          }
        },
        child: dashboardAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => DashboardErrorView(
            error: error,
            onRetry: () => ref.invalidate(dashboardProvider(widget.leagueId)),
          ),
          data: (dashboard) => dashboard.isEmpty
              ? _EmptyDashboardView(
                  leagueId: widget.leagueId,
                  canImport: canImport,
                  canSleeperSync: canSleeperSync,
                  onSleeperSync: _syncSleeper,
                )
              : _DashboardBody(
                  dashboard: dashboard,
                  onSeasonSelected: _selectSeason,
                ),
        ),
      ),
    );
  }

  static bool _canImport(WidgetRef ref, String leagueId) {
    return watchCanManageLeague(ref, leagueId);
  }

  /// Owner/Admin + Sleeper-Plattform mit gesetzter external_id.
  static bool _canSleeperSync(WidgetRef ref, String leagueId) {
    if (!_canImport(ref, leagueId)) {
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
            league.externalId != null &&
            league.externalId!.trim().isNotEmpty;
      }
    }
    return false;
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.dashboard,
    required this.onSeasonSelected,
  });

  final LeagueDashboard dashboard;
  final ValueChanged<String> onSeasonSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = AppBreakpoints.isExpanded(
          MediaQuery.sizeOf(context).width,
        );
        final tablet = AppBreakpoints.isMediumOrUp(
          MediaQuery.sizeOf(context).width,
        );

        final left = [
          RivalryBanner(leagueId: dashboard.leagueId),
          const SizedBox(height: 24),
          _StandingsSection(
            dashboard: dashboard,
            onSeasonSelected: onSeasonSelected,
          ),
        ];
        final right = [
          FactOfTheDay(leagueId: dashboard.leagueId),
          const SizedBox(height: 24),
          _SeasonSection(
            dashboard: dashboard,
            onSeasonSelected: onSeasonSelected,
          ),
          const SizedBox(height: 24),
          _AllTimeSection(dashboard: dashboard),
        ];

        if (wide) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: left,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: right,
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            RivalryBanner(leagueId: dashboard.leagueId),
            const SizedBox(height: 16),
            FactOfTheDay(leagueId: dashboard.leagueId),
            const SizedBox(height: 24),
            _StandingsSection(
              dashboard: dashboard,
              onSeasonSelected: onSeasonSelected,
            ),
            const SizedBox(height: 24),
            if (tablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SeasonSection(
                      dashboard: dashboard,
                      onSeasonSelected: onSeasonSelected,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: _AllTimeSection(dashboard: dashboard)),
                ],
              )
            else ...[
              _SeasonSection(
                dashboard: dashboard,
                onSeasonSelected: onSeasonSelected,
              ),
              const SizedBox(height: 24),
              _AllTimeSection(dashboard: dashboard),
            ],
          ],
        );
      },
    );
  }
}

class _AllTimeSection extends StatelessWidget {
  const _AllTimeSection({required this.dashboard});

  final LeagueDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('All-Time', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Karriere über alle importierten Saisons',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        HighlightCardsRow(
          cards: [
            HighlightCard(
              title: 'GOAT',
              icon: Icons.military_tech_outlined,
              highlight: dashboard.goat,
              emptyLabel: 'Keine Daten',
            ),
            HighlightCard(
              title: 'Top-Scorer',
              icon: Icons.local_fire_department_outlined,
              highlight: dashboard.allTimeTopScorer,
              emptyLabel: 'Keine Daten',
            ),
          ],
        ),
      ],
    );
  }
}

class _SeasonSection extends StatelessWidget {
  const _SeasonSection({
    required this.dashboard,
    required this.onSeasonSelected,
  });

  final LeagueDashboard dashboard;
  final ValueChanged<String> onSeasonSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
            if (dashboard.seasons.length > 1)
              _SeasonSwitcher(
                seasons: dashboard.seasons,
                selectedSeasonId: dashboard.selectedSeasonId,
                onSelected: onSeasonSelected,
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          dashboard.seasonYear == null
              ? 'Highlights der gewählten Saison'
              : dashboard.seasonComplete
              ? 'Saison ${dashboard.seasonYear} · abgeschlossen'
              : 'Saison ${dashboard.seasonYear} · laufend',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        HighlightCardsRow(
          cards: [
            HighlightCard(
              title: 'Champion',
              icon: Icons.emoji_events,
              highlight: dashboard.seasonChampion,
              emptyLabel: 'Kein Titel',
            ),
            HighlightCard(
              title: 'Top-Scorer',
              icon: Icons.trending_up,
              highlight: dashboard.seasonTopScorer,
              emptyLabel: 'Keine Daten',
            ),
          ],
        ),
      ],
    );
  }
}

class _StandingsSection extends StatelessWidget {
  const _StandingsSection({
    required this.dashboard,
    required this.onSeasonSelected,
  });

  final LeagueDashboard dashboard;
  final ValueChanged<String> onSeasonSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Tabelle', style: theme.textTheme.titleLarge)),
            if (dashboard.seasons.length > 1)
              _SeasonSwitcher(
                seasons: dashboard.seasons,
                selectedSeasonId: dashboard.selectedSeasonId,
                onSelected: onSeasonSelected,
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          dashboard.seasonYear == null
              ? 'Nach Regular-Season-Rang bzw. Record'
              : dashboard.seasonComplete
              ? 'Saison ${dashboard.seasonYear}, abgeschlossen'
              : 'Saison ${dashboard.seasonYear}, laufend',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (dashboard.standings.isEmpty)
          const _EmptyStandingsCard()
        else
          StandingsTable(standings: dashboard.standings),
      ],
    );
  }
}

class _SeasonSwitcher extends StatelessWidget {
  const _SeasonSwitcher({
    required this.seasons,
    required this.selectedSeasonId,
    required this.onSelected,
  });

  final List<DashboardSeason> seasons;
  final String? selectedSeasonId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveId = selectedSeasonId ?? seasons.first.id;

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: effectiveId,
        borderRadius: BorderRadius.circular(12),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
        items: [
          for (final season in seasons)
            DropdownMenuItem(
              value: season.id,
              child: Text(
                season.isComplete ? '${season.year}' : '${season.year} · läuft',
              ),
            ),
        ],
        onChanged: (value) {
          if (value != null) {
            onSelected(value);
          }
        },
      ),
    );
  }
}

class _EmptyStandingsCard extends StatelessWidget {
  const _EmptyStandingsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Für diese Saison gibt es noch keine Tabelle.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _EmptyDashboardView extends StatelessWidget {
  const _EmptyDashboardView({
    required this.leagueId,
    required this.canImport,
    required this.canSleeperSync,
    required this.onSleeperSync,
  });

  final String leagueId;
  final bool canImport;
  final bool canSleeperSync;
  final VoidCallback onSleeperSync;

  @override
  Widget build(BuildContext context) {
    final body = canSleeperSync
        ? 'Über das Sync-Symbol kannst du die Sleeper-Liga importieren '
              '(optional zusätzlich Excel).'
        : canImport
        ? 'Lege eine Saison manuell an — auch für vergangene Jahre — '
              'oder importiere historische Daten per Excel.'
        : 'Sobald Owner oder Admins Saisons angelegt haben, '
              'erscheinen Tabelle und Highlights hier.';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        AppEmptyState(
          title: 'Noch keine Saisons',
          body: body,
          actions: [
            if (canSleeperSync)
              FilledButton.tonalIcon(
                onPressed: onSleeperSync,
                icon: const Icon(Icons.sync),
                label: const Text('Sleeper-Sync'),
              ),
            if (canImport)
              FilledButton(
                onPressed: () =>
                    context.push(AppRoutes.leagueSeasons(leagueId)),
                child: const Text(SeasonMessages.createSeasonCta),
              ),
          ],
        ),
      ],
    );
  }
}
