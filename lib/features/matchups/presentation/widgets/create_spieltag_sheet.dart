import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/create_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_manager_option.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/matchup_pair_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/update_spieltag_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Pairing-Sheet zum Anlegen oder Bearbeiten eines Spieltags.
///
/// Teilpaarungen sind erlaubt — nicht alle Manager müssen gepaart sein.
/// Kein [DropdownButton] im Sheet — Overlay friert in Modal-Sheets ein.
class CreateSpieltagSheet extends ConsumerStatefulWidget {
  const CreateSpieltagSheet({
    required this.seasonId,
    required this.initialWeek,
    required this.existingWeeks,
    this.existingMatchups = const [],
    super.key,
  });

  final String seasonId;
  final int initialWeek;
  final List<int> existingWeeks;

  /// Vorhandene Matchups → Bearbeiten-Modus.
  final List<SpieltagMatchup> existingMatchups;

  bool get isEditing => existingMatchups.isNotEmpty;

  static Future<bool?> show(
    BuildContext context, {
    required String seasonId,
    required int initialWeek,
    required List<int> existingWeeks,
    List<SpieltagMatchup> existingMatchups = const [],
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.92;
        return SizedBox(
          height: height,
          child: CreateSpieltagSheet(
            seasonId: seasonId,
            initialWeek: initialWeek,
            existingWeeks: existingWeeks,
            existingMatchups: existingMatchups,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<CreateSpieltagSheet> createState() =>
      _CreateSpieltagSheetState();
}

class _CreateSpieltagSheetState extends ConsumerState<CreateSpieltagSheet> {
  late int _week;
  var _isPlayoff = false;
  var _isConsolation = false;
  var _saving = false;
  String? _formError;
  String? _pendingManagerId;
  final _pairs = <_DraftPair>[];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      final first = widget.existingMatchups.first;
      _week = first.week;
      _isPlayoff = first.isPlayoff;
      _isConsolation = first.isConsolation;
      for (final matchup in widget.existingMatchups) {
        _pairs.add(
          _DraftPair(
            homeId: matchup.homeManagerId,
            awayId: matchup.awayManagerId,
            existingId: matchup.id,
            isFinal: matchup.isFinal,
          ),
        );
      }
    } else {
      final nextWeek = widget.existingWeeks.isEmpty
          ? widget.initialWeek
          : widget.existingWeeks.last + 1;
      _week = nextWeek > 0 ? nextWeek : 1;
    }
  }

  Future<void> _pickWeek() async {
    if (widget.isEditing) {
      return;
    }
    final controller = TextEditingController(text: '$_week');
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Spieltag'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Wochennummer',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(controller.text.trim());
                if (value == null || value <= 0) {
                  return;
                }
                Navigator.pop(context, value);
              },
              child: const Text('Übernehmen'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null && mounted) {
      setState(() => _week = result);
    }
  }

  void _onManagerTap(MatchupManagerOption manager) {
    setState(() {
      _formError = null;
      if (_pendingManagerId == null) {
        _pendingManagerId = manager.id;
        return;
      }
      if (_pendingManagerId == manager.id) {
        _pendingManagerId = null;
        return;
      }
      _pairs.add(
        _DraftPair(
          homeId: _pendingManagerId!,
          awayId: manager.id,
        ),
      );
      _pendingManagerId = null;
    });
  }

  Future<void> _removePair(int index) async {
    final pair = _pairs[index];
    if (pair.isFinal) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Finales Matchup entfernen?'),
            content: const Text(
              'Dieses Matchup hat bereits ein Ergebnis. '
              'Entfernen löscht Score und Tipps unwiderruflich.',
            ),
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
          );
        },
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    setState(() {
      _pairs.removeAt(index);
      _formError = null;
    });
  }

  Set<String> get _assignedIds {
    return {
      for (final pair in _pairs) ...[pair.homeId, pair.awayId],
    };
  }

  Future<void> _save() async {
    if (_pairs.isEmpty) {
      setState(() => _formError = 'Mindestens eine Paarung ist nötig.');
      return;
    }
    if (!widget.isEditing && widget.existingWeeks.contains(_week)) {
      setState(() {
        _formError = 'Spieltag $_week existiert bereits. '
            'Bearbeite ihn über das Stift-Symbol.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _formError = null;
    });

    final pairs = [
      for (final pair in _pairs)
        MatchupPairInput(
          homeManagerId: pair.homeId,
          awayManagerId: pair.awayId,
        ),
    ];

    try {
      final repo = ref.read(matchupsRepositoryProvider);
      if (widget.isEditing) {
        await repo.updateSpieltag(
          UpdateSpieltagInput(
            seasonId: widget.seasonId,
            week: _week,
            isPlayoff: _isPlayoff,
            isConsolation: _isConsolation,
            pairs: pairs,
          ),
        );
      } else {
        await repo.createSpieltag(
          CreateSpieltagInput(
            seasonId: widget.seasonId,
            week: _week,
            isPlayoff: _isPlayoff,
            isConsolation: _isConsolation,
            pairs: pairs,
          ),
        );
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on MatchupFailure catch (failure) {
      if (mounted) {
        setState(() => _formError = MatchupMessages.forFailure(failure));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _nameOf(List<MatchupManagerOption> managers, String id) {
    for (final m in managers) {
      if (m.id == id) {
        return m.displayName;
      }
    }
    return 'Unbekannt';
  }

  @override
  Widget build(BuildContext context) {
    final managersAsync =
        ref.watch(matchupSeasonManagersProvider(widget.seasonId));
    final theme = Theme.of(context);
    final title = widget.isEditing
        ? MatchupMessages.editSpieltagTitle
        : MatchupMessages.createSpieltagTitle;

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
                  title,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const AppLoadingIndicator.small()
                    : const Text('Speichern'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: managersAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => MatchupErrorView(
              error: error,
              onRetry: () => ref.invalidate(
                matchupSeasonManagersProvider(widget.seasonId),
              ),
            ),
            data: (managers) {
              if (managers.length < 2) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Mindestens zwei Manager mit Season-Entry werden benötigt.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final assigned = _assignedIds;
              final unassigned = [
                for (final m in managers)
                  if (!assigned.contains(m.id)) m,
              ];

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  32 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(MatchupMessages.weekLabel(_week)),
                    subtitle: Text(
                      widget.isEditing
                          ? 'Woche ist festgelegt'
                          : 'Tippen zum Ändern',
                    ),
                    trailing: widget.isEditing
                        ? null
                        : const Icon(Icons.edit_outlined),
                    onTap: _saving || widget.isEditing ? null : _pickWeek,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(MatchupMessages.playoff),
                    value: _isPlayoff,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _isPlayoff = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(MatchupMessages.consolation),
                    value: _isConsolation,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _isConsolation = value),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    MatchupMessages.pairHint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    MatchupMessages.partialPairHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _formError!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text('Paarungen', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_pairs.isEmpty)
                    Text(
                      'Noch keine Paarungen.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  for (var i = 0; i < _pairs.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${_nameOf(managers, _pairs[i].homeId)} vs '
                        '${_nameOf(managers, _pairs[i].awayId)}',
                      ),
                      subtitle: _pairs[i].isFinal
                          ? const Text(MatchupMessages.finalMatchup)
                          : null,
                      trailing: IconButton(
                        tooltip: 'Entfernen',
                        onPressed: _saving ? null : () => _removePair(i),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  if (unassigned.isEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      MatchupMessages.allPaired,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    Text(
                      _pendingManagerId == null
                          ? 'Noch nicht gepaart (${unassigned.length})'
                          : 'Gegner wählen',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final manager in unassigned)
                          FilterChip(
                            selected: _pendingManagerId == manager.id,
                            label: Text(manager.displayName),
                            onSelected: _saving
                                ? null
                                : (_) => _onManagerTap(manager),
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DraftPair {
  const _DraftPair({
    required this.homeId,
    required this.awayId,
    this.existingId,
    this.isFinal = false,
  });

  final String homeId;
  final String awayId;
  final String? existingId;
  final bool isFinal;
}
