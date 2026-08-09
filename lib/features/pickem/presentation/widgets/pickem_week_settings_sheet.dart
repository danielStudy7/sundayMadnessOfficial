import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_deadline_suggestions.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/upsert_pickem_week_config_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Absolute Tip- und Abschluss-Frist für einen Spieltag.
class PickemWeekSettingsSheet extends ConsumerStatefulWidget {
  const PickemWeekSettingsSheet({
    required this.seasonId,
    required this.week,
    required this.settings,
    this.config,
    super.key,
  });

  final String seasonId;
  final int week;
  final PickemLeagueSettings settings;
  final PickemWeekConfig? config;

  static Future<bool?> show(
    BuildContext context, {
    required String seasonId,
    required int week,
    required PickemLeagueSettings settings,
    PickemWeekConfig? config,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: PickemWeekSettingsSheet(
          seasonId: seasonId,
          week: week,
          settings: settings,
          config: config,
        ),
      ),
    );
  }

  @override
  ConsumerState<PickemWeekSettingsSheet> createState() =>
      _PickemWeekSettingsSheetState();
}

class _PickemWeekSettingsSheetState
    extends ConsumerState<PickemWeekSettingsSheet> {
  late DateTime _pickDeadline;
  late DateTime _closesAt;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final config = widget.config;
    final suggestedPick = PickemDeadlineSuggestions.suggestPickDeadline(
      widget.settings,
    );
    _pickDeadline = config?.pickDeadlineAt ?? suggestedPick;
    _closesAt = config?.closesAt ??
        PickemDeadlineSuggestions.suggestCloseAt(
          widget.settings,
          after: _pickDeadline,
        );
  }

  Future<void> _pickDateTime({
    required DateTime current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 1),
      lastDate: DateTime(current.year + 2),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) {
      return;
    }
    onPicked(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(pickemRepositoryProvider).upsertWeekConfig(
            UpsertPickemWeekConfigInput(
              seasonId: widget.seasonId,
              week: widget.week,
              pickDeadlineAt: _pickDeadline,
              closesAt: _closesAt,
            ),
          );
      ref.invalidate(pickemWeeksProvider(widget.seasonId));
      ref.invalidate(
        pickemWeekMatchupsProvider((
          seasonId: widget.seasonId,
          week: widget.week,
        )),
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on PickemFailure catch (failure) {
      if (mounted) {
        setState(() => _error = PickemMessages.forFailure(failure));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _applySuggestions() {
    final pick = PickemDeadlineSuggestions.suggestPickDeadline(widget.settings);
    setState(() {
      _pickDeadline = pick;
      _closesAt = PickemDeadlineSuggestions.suggestCloseAt(
        widget.settings,
        after: pick,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${PickemMessages.weekSettingsTitle} · '
            '${PickemMessages.weekLabel(widget.week)}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Vorschlag aus Liga-Standard: Tipps '
            '${PickemMessages.leagueDefaultSummary(
              dow: widget.settings.pickDeadlineDow,
              hour: widget.settings.pickDeadlineHour,
              minute: widget.settings.pickDeadlineMinute,
            )}, Abschluss '
            '${PickemMessages.leagueDefaultSummary(
              dow: widget.settings.closeDow,
              hour: widget.settings.closeHour,
              minute: widget.settings.closeMinute,
            )}.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _saving ? null : _applySuggestions,
            child: const Text('Standard vorschlagen'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(PickemMessages.pickDeadlineLabel),
            subtitle: Text(PickemMessages.formatDateTime(_pickDeadline)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _saving
                ? null
                : () => _pickDateTime(
                      current: _pickDeadline,
                      onPicked: (v) => setState(() => _pickDeadline = v),
                    ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(PickemMessages.closeAtLabel),
            subtitle: Text(PickemMessages.formatDateTime(_closesAt)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _saving
                ? null
                : () => _pickDateTime(
                      current: _closesAt,
                      onPicked: (v) => setState(() => _closesAt = v),
                    ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const AppLoadingIndicator.small()
                : const Text('Speichern'),
          ),
        ],
      ),
    );
  }
}
