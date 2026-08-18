import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_validators.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/add_participant_sheet.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/edit_season_entry_dialog.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/season_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Stammdaten, Teilnehmer und Tabelle einer Saison.
class SeasonDetailPage extends ConsumerStatefulWidget {
  const SeasonDetailPage({
    required this.leagueId,
    required this.seasonId,
    super.key,
  });

  static const String routeName = 'league-season-detail';

  final String leagueId;
  final String seasonId;

  @override
  ConsumerState<SeasonDetailPage> createState() => _SeasonDetailPageState();
}

class _SeasonDetailPageState extends ConsumerState<SeasonDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _yearController = TextEditingController();
  final _gamesController = TextEditingController();
  var _isComplete = false;
  String? _championId;
  String? _runnerUpId;
  String? _toiletBowlId;
  String? _appliedRevision;
  var _busy = false;

  @override
  void dispose() {
    _yearController.dispose();
    _gamesController.dispose();
    super.dispose();
  }

  void _scheduleApply(LeagueSeason season) {
    final revision =
        '${season.year}|${season.regularSeasonGames}|${season.isComplete}|'
        '${season.championId}|${season.runnerUpId}|${season.toiletBowlId}';
    if (_appliedRevision == revision || _busy) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _appliedRevision == revision || _busy) {
        return;
      }
      setState(() {
        _appliedRevision = revision;
        _yearController.text = '${season.year}';
        _gamesController.text = '${season.regularSeasonGames ?? 14}';
        _isComplete = season.isComplete;
        _championId = season.championId;
        _runnerUpId = season.runnerUpId;
        _toiletBowlId = season.toiletBowlId;
      });
    });
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
      invalidateLeagueSeasonCaches(
        ref,
        leagueId: widget.leagueId,
        seasonId: widget.seasonId,
      );
      if (success != null) {
        _showMessage(success);
      }
    } on SeasonFailure catch (failure) {
      _showMessage(SeasonMessages.forFailure(failure));
    } catch (_) {
      _showMessage(SeasonMessages.forFailure(const SeasonUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveMeta() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return Future.value();
    }
    final year = SeasonYearValidator.parse(_yearController.text);
    final games = SeasonGamesValidator.parse(_gamesController.text);
    if (year == null || games == null) {
      return Future.value();
    }
    return _run(
      () => ref.read(seasonsRepositoryProvider).updateSeason(
            UpdateSeasonInput(
              seasonId: widget.seasonId,
              year: year,
              regularSeasonGames: games,
              isComplete: _isComplete,
              championId: _championId,
              runnerUpId: _runnerUpId,
              toiletBowlId: _toiletBowlId,
            ),
          ),
      success: SeasonMessages.updated,
    );
  }

  Future<void> _addParticipant(List<SeasonParticipant> participants) async {
    final added = await AddParticipantSheet.show(
      context,
      leagueId: widget.leagueId,
      seasonId: widget.seasonId,
      existingManagerIds: {
        for (final p in participants) p.managerId,
      },
    );
    if (added == true) {
      invalidateLeagueSeasonCaches(
        ref,
        leagueId: widget.leagueId,
        seasonId: widget.seasonId,
      );
      _showMessage(SeasonMessages.participantAdded);
    }
  }

  Future<void> _editEntry(SeasonParticipant participant) async {
    final input = await EditSeasonEntryDialog.show(
      context,
      participant: participant,
    );
    if (input == null) {
      return;
    }
    await _run(
      () => ref.read(seasonsRepositoryProvider).updateParticipant(input),
      success: SeasonMessages.entryUpdated,
    );
  }

  Future<void> _removeParticipant(SeasonParticipant participant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Teilnehmer entfernen'),
        content: Text('${participant.displayName} aus dieser Saison entfernen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _run(
      () => ref.read(seasonsRepositoryProvider).removeParticipant(
            seasonId: widget.seasonId,
            managerId: participant.managerId,
          ),
      success: SeasonMessages.participantRemoved,
    );
  }

  Future<void> _recompute() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(SeasonMessages.recomputeStandings),
        content: const Text(
          'Wins, Losses, Points und Regular-Season-Rang werden aus finalen '
          'Regular-Season-Matchups neu berechnet. Playoff-Flags und Ehren '
          'bleiben unverändert.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Berechnen'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _run(
      () => ref
          .read(seasonsRepositoryProvider)
          .recomputeStandingsFromMatchups(widget.seasonId),
      success: SeasonMessages.standingsRecomputed,
    );
  }

  Future<void> _delete(LeagueSeason season) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(SeasonMessages.deleteSeason),
        content: Text(SeasonMessages.deleteConfirm(season.year)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    var deleted = false;
    await _run(() async {
      await ref.read(seasonsRepositoryProvider).deleteSeason(widget.seasonId);
      final selected = ref.read(selectedSeasonIdProvider(widget.leagueId));
      if (selected == widget.seasonId) {
        ref.read(selectedSeasonIdProvider(widget.leagueId).notifier).state =
            null;
      }
      deleted = true;
    }, success: SeasonMessages.deleted);
    if (deleted && mounted) {
      context.go(AppRoutes.leagueSeasons(widget.leagueId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final seasonAsync = ref.watch(seasonProvider(widget.seasonId));
    final participantsAsync =
        ref.watch(seasonParticipantsProvider(widget.seasonId));
    final canManage = _canManage(ref, widget.leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SeasonMessages.detailTitle),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: seasonAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => SeasonErrorView(
            error: error,
            onRetry: () => ref.invalidate(seasonProvider(widget.seasonId)),
          ),
          data: (season) {
            _scheduleApply(season);
            final participants = participantsAsync.valueOrNull ?? const [];
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  TextFormField(
                    controller: _yearController,
                    decoration: const InputDecoration(
                      labelText: SeasonMessages.yearLabel,
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: SeasonYearValidator.validate,
                    enabled: canManage && !_busy,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _gamesController,
                    decoration: const InputDecoration(
                      labelText: SeasonMessages.gamesLabel,
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: SeasonGamesValidator.validate,
                    enabled: canManage && !_busy,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(SeasonMessages.completeLabel),
                    value: _isComplete,
                    onChanged: canManage && !_busy
                        ? (value) => setState(() => _isComplete = value)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  _HonorDropdown(
                    label: SeasonMessages.championLabel,
                    value: _championId,
                    participants: participants,
                    enabled: canManage && !_busy,
                    onChanged: (id) => setState(() => _championId = id),
                  ),
                  const SizedBox(height: 12),
                  _HonorDropdown(
                    label: SeasonMessages.runnerUpLabel,
                    value: _runnerUpId,
                    participants: participants,
                    enabled: canManage && !_busy,
                    onChanged: (id) => setState(() => _runnerUpId = id),
                  ),
                  const SizedBox(height: 12),
                  _HonorDropdown(
                    label: SeasonMessages.toiletLabel,
                    value: _toiletBowlId,
                    participants: participants,
                    enabled: canManage && !_busy,
                    onChanged: (id) => setState(() => _toiletBowlId = id),
                  ),
                  if (canManage) ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _saveMeta,
                      child: _busy
                          ? const AppLoadingIndicator.small()
                          : const Text(SeasonMessages.save),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          SeasonMessages.participantsLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (canManage)
                        IconButton(
                          tooltip: SeasonMessages.addParticipant,
                          onPressed: _busy
                              ? null
                              : () => _addParticipant(participants),
                          icon: const Icon(Icons.person_add_alt),
                        ),
                    ],
                  ),
                  participantsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: AppLoadingIndicator()),
                    ),
                    error: (error, _) => SeasonErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(
                        seasonParticipantsProvider(widget.seasonId),
                      ),
                    ),
                    data: (rows) {
                      if (rows.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Noch keine Teilnehmer. Ohne Teilnehmer kannst du '
                            'keine Spieltage paaren.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final row in rows)
                            Card(
                              child: ListTile(
                                title: Text(row.displayName),
                                subtitle: Text(
                                  '${row.record} · ${row.pointsFor.toStringAsFixed(0)} PF'
                                  '${row.madePlayoffs ? ' · PO' : ''}',
                                ),
                                trailing: canManage
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Tabelle bearbeiten',
                                            onPressed: _busy
                                                ? null
                                                : () => _editEntry(row),
                                            icon: const Icon(Icons.edit_outlined),
                                          ),
                                          IconButton(
                                            tooltip: 'Entfernen',
                                            onPressed: _busy
                                                ? null
                                                : () => _removeParticipant(row),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                          ),
                                        ],
                                      )
                                    : null,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  if (canManage) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _recompute,
                      icon: const Icon(Icons.calculate_outlined),
                      label: const Text(SeasonMessages.recomputeStandings),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(
                              selectedSeasonIdProvider(widget.leagueId).notifier,
                            )
                            .state = widget.seasonId;
                        context.go(AppRoutes.leagueMatchups(widget.leagueId));
                      },
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text(SeasonMessages.openMatchups),
                    ),
                    const SizedBox(height: 24),
                    TextButton.icon(
                      onPressed: _busy ? null : () => _delete(season),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text(SeasonMessages.deleteSeason),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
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

class _HonorDropdown extends StatelessWidget {
  const _HonorDropdown({
    required this.label,
    required this.value,
    required this.participants,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<SeasonParticipant> participants;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final ids = {for (final p in participants) p.managerId};
    final effective = value != null && ids.contains(value) ? value : null;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          isExpanded: true,
          value: effective,
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text(SeasonMessages.noneHonor),
            ),
            for (final participant in participants)
              DropdownMenuItem<String?>(
                value: participant.managerId,
                child: Text(participant.displayName),
              ),
          ],
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
