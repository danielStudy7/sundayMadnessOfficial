import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/import/domain/entities/sleeper_available_season.dart';
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/presentation/providers/import_providers.dart';
import 'package:sunday_madness_official/features/import/presentation/utils/import_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Lädt verfügbare Sleeper-Jahre und lässt den User welche auswählen.
class SleeperYearPickerDialog extends ConsumerStatefulWidget {
  const SleeperYearPickerDialog({required this.leagueId, super.key});

  final String leagueId;

  /// `null` = abgebrochen, sonst die gewählten Jahre (nicht leer).
  static Future<List<int>?> show(
    BuildContext context, {
    required String leagueId,
  }) {
    return showDialog<List<int>>(
      context: context,
      builder: (context) => SleeperYearPickerDialog(leagueId: leagueId),
    );
  }

  @override
  ConsumerState<SleeperYearPickerDialog> createState() =>
      _SleeperYearPickerDialogState();
}

class _SleeperYearPickerDialogState
    extends ConsumerState<SleeperYearPickerDialog> {
  var _loading = true;
  ImportFailure? _failure;
  List<SleeperAvailableSeason> _seasons = const [];
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });

    try {
      final seasons =
          await ref.read(sleeperImportRepositoryProvider).listAvailableSeasons(
                leagueId: widget.leagueId,
              );
      if (!mounted) {
        return;
      }
      setState(() {
        _seasons = seasons;
        _selected
          ..clear()
          ..addAll(seasons.map((s) => s.year));
        _loading = false;
      });
    } on ImportFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() {
        _failure = failure;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _failure = const ImportUnknownFailure();
        _loading = false;
      });
    }
  }

  void _toggle(int year, bool? checked) {
    setState(() {
      if (checked == true) {
        _selected.add(year);
      } else {
        _selected.remove(year);
      }
    });
  }

  void _selectAll(bool select) {
    setState(() {
      _selected
        ..clear()
        ..addAll(select ? _seasons.map((s) => s.year) : const <int>[]);
    });
  }

  String _statusLabel(String? status) {
    return switch (status) {
      'complete' => 'abgeschlossen',
      'in_season' => 'laufend',
      'drafting' => 'Draft',
      'pre_draft' => 'vor Draft',
      _ => status ?? '',
    };
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sleeper-Historie importieren'),
      content: SizedBox(
        width: 420,
        child: _buildBody(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: !_loading && _failure == null && _selected.isNotEmpty
              ? () {
                  final years = _selected.toList()..sort();
                  Navigator.pop(context, years);
                }
              : null,
          child: Text(
            _selected.isEmpty
                ? 'Importieren'
                : _selected.length == _seasons.length && _seasons.length > 1
                    ? 'Gesamte Historie (${_selected.length})'
                    : 'Importieren (${_selected.length})',
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const SizedBox(
        height: 120,
        child: Center(child: AppLoadingIndicator()),
      );
    }

    if (_failure != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ImportMessages.forFailure(_failure!)),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _load,
            child: const Text('Erneut laden'),
          ),
        ],
      );
    }

    if (_seasons.isEmpty) {
      return const Text('Keine Sleeper-Saisons gefunden.');
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Alle über Sleeper verknüpften Saisons (previous_league_id). '
          'Standard: gesamte Historie ausgewählt.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(
              onPressed: () => _selectAll(true),
              child: const Text('Alle'),
            ),
            TextButton(
              onPressed: () => _selectAll(false),
              child: const Text('Keine'),
            ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _seasons.length,
            itemBuilder: (context, index) {
              final season = _seasons[index];
              final status = _statusLabel(season.status);
              return CheckboxListTile(
                dense: true,
                value: _selected.contains(season.year),
                onChanged: (checked) => _toggle(season.year, checked),
                title: Text('${season.year}'),
                subtitle: status.isEmpty ? null : Text(status),
                controlAffinity: ListTileControlAffinity.leading,
              );
            },
          ),
        ),
      ],
    );
  }
}
