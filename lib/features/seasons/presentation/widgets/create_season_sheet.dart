import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/create_season_input.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/league_season.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_validators.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/create_historical_manager_dialog.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/season_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Sheet zum Anlegen einer Saison inkl. Vergangenheit und Teilnehmer.
class CreateSeasonSheet extends ConsumerStatefulWidget {
  const CreateSeasonSheet({
    required this.leagueId,
    this.defaultGames = 14,
    super.key,
  });

  final String leagueId;
  final int defaultGames;

  static Future<LeagueSeason?> show(
    BuildContext context, {
    required String leagueId,
    int defaultGames = 14,
  }) {
    return showModalBottomSheet<LeagueSeason>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.92;
        return SizedBox(
          height: height,
          child: CreateSeasonSheet(
            leagueId: leagueId,
            defaultGames: defaultGames,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<CreateSeasonSheet> createState() => _CreateSeasonSheetState();
}

class _CreateSeasonSheetState extends ConsumerState<CreateSeasonSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _yearController;
  late final TextEditingController _gamesController;
  late var _isComplete = false;
  final _selectedIds = <String>{};
  var _didPrefill = false;
  var _saving = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _yearController = TextEditingController(text: '${now.year}');
    _gamesController = TextEditingController(text: '${widget.defaultGames}');
    _isComplete = SeasonYearValidator.isCompleteByDefault(now.year);
  }

  @override
  void dispose() {
    _yearController.dispose();
    _gamesController.dispose();
    super.dispose();
  }

  void _onYearChanged(String value) {
    final year = SeasonYearValidator.parse(value);
    if (year == null) {
      return;
    }
    setState(() {
      _isComplete = SeasonYearValidator.isCompleteByDefault(year);
    });
  }

  Future<void> _createManager() async {
    final created = await CreateHistoricalManagerDialog.show(context);
    if (created == null || !mounted) {
      return;
    }
    ref.invalidate(eligibleManagersProvider(widget.leagueId));
    setState(() => _selectedIds.add(created.id));
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) {
      return;
    }
    final year = SeasonYearValidator.parse(_yearController.text);
    final games = SeasonGamesValidator.parse(_gamesController.text);
    if (year == null || games == null) {
      return;
    }

    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      final season = await ref.read(seasonsRepositoryProvider).createSeason(
            CreateSeasonInput(
              leagueId: widget.leagueId,
              year: year,
              regularSeasonGames: games,
              managerIds: _selectedIds.toList(growable: false),
              isComplete: _isComplete,
            ),
          );
      if (mounted) {
        Navigator.pop(context, season);
      }
    } on SeasonFailure catch (failure) {
      setState(() => _formError = SeasonMessages.forFailure(failure));
    } catch (_) {
      setState(
        () => _formError =
            SeasonMessages.forFailure(const SeasonUnknownFailure()),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final managersAsync = ref.watch(eligibleManagersProvider(widget.leagueId));
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Schließen',
                onPressed: _saving ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
              Expanded(
                child: Text(
                  SeasonMessages.createTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const AppLoadingIndicator.small()
                    : const Text('Anlegen'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: managersAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => SeasonErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(eligibleManagersProvider(widget.leagueId)),
            ),
            data: (managers) {
              if (!_didPrefill && managers.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted || _didPrefill) {
                    return;
                  }
                  setState(() {
                    _didPrefill = true;
                    for (final manager in managers) {
                      if (manager.isActive && manager.isLeagueMember) {
                        _selectedIds.add(manager.id);
                      }
                    }
                  });
                });
              }

              return Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    32 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  children: [
                    TextFormField(
                      controller: _yearController,
                      decoration: const InputDecoration(
                        labelText: SeasonMessages.yearLabel,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: SeasonYearValidator.validate,
                      enabled: !_saving,
                      onChanged: _onYearChanged,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _gamesController,
                      decoration: const InputDecoration(
                        labelText: SeasonMessages.gamesLabel,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: SeasonGamesValidator.validate,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(SeasonMessages.completeLabel),
                      value: _isComplete,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _isComplete = value),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            SeasonMessages.participantsLabel,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _saving ? null : _createManager,
                          icon: const Icon(Icons.person_add_alt),
                          label: const Text(SeasonMessages.createManager),
                        ),
                      ],
                    ),
                    if (managers.isEmpty)
                      Text(
                        'Keine Manager in der Liga. Lege einen historischen '
                        'Manager an oder lade Mitglieder ein.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      for (final manager in managers)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _selectedIds.contains(manager.id),
                          onChanged: _saving
                              ? null
                              : (checked) {
                                  setState(() {
                                    if (checked ?? false) {
                                      _selectedIds.add(manager.id);
                                    } else {
                                      _selectedIds.remove(manager.id);
                                    }
                                  });
                                },
                          title: Text(manager.displayName),
                          subtitle: () {
                            final bits = [
                              if (manager.isLeagueMember) 'Mitglied',
                              if (!manager.isActive) 'ausgetreten',
                            ];
                            if (bits.isEmpty) {
                              return null;
                            }
                            return Text(bits.join(' · '));
                          }(),
                        ),
                    if (_formError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _formError!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
