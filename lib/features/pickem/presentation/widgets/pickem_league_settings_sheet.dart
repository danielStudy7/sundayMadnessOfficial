import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/update_pickem_league_settings_input.dart';
import 'package:sunday_madness_official/features/pickem/domain/failures/pickem_failure.dart';
import 'package:sunday_madness_official/features/pickem/presentation/providers/pickem_providers.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Liga-Standards: Tip-Frist (Do 23:59) und Abschluss (Di 09:00).
class PickemLeagueSettingsSheet extends ConsumerStatefulWidget {
  const PickemLeagueSettingsSheet({
    required this.leagueId,
    required this.settings,
    super.key,
  });

  final String leagueId;
  final PickemLeagueSettings settings;

  static Future<bool?> show(
    BuildContext context, {
    required String leagueId,
    required PickemLeagueSettings settings,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: PickemLeagueSettingsSheet(
          leagueId: leagueId,
          settings: settings,
        ),
      ),
    );
  }

  @override
  ConsumerState<PickemLeagueSettingsSheet> createState() =>
      _PickemLeagueSettingsSheetState();
}

class _PickemLeagueSettingsSheetState
    extends ConsumerState<PickemLeagueSettingsSheet> {
  late int _pickDow;
  late TimeOfDay _pickTime;
  late int _closeDow;
  late TimeOfDay _closeTime;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final s = widget.settings;
    _pickDow = s.pickDeadlineDow;
    _pickTime = TimeOfDay(hour: s.pickDeadlineHour, minute: s.pickDeadlineMinute);
    _closeDow = s.closeDow;
    _closeTime = TimeOfDay(hour: s.closeHour, minute: s.closeMinute);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(pickemRepositoryProvider).updateLeagueSettings(
            UpdatePickemLeagueSettingsInput(
              leagueId: widget.leagueId,
              pickDeadlineDow: _pickDow,
              pickDeadlineHour: _pickTime.hour,
              pickDeadlineMinute: _pickTime.minute,
              closeDow: _closeDow,
              closeHour: _closeTime.hour,
              closeMinute: _closeTime.minute,
            ),
          );
      ref.invalidate(pickemLeagueSettingsProvider(widget.leagueId));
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

  Future<void> _pickTimeOfDay({
    required TimeOfDay current,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            PickemMessages.settingsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Gilt für neue Spieltage als Vorschlag. Pro Spieltag kannst du '
            'Datum und Uhrzeit abweichend setzen.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          Text(
            PickemMessages.leaguePickDefault,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  // ignore: deprecated_member_use
                  value: _pickDow,
                  decoration: const InputDecoration(
                    labelText: 'Wochentag',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (var i = 1; i <= 7; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(PickemMessages.weekdayName(i)),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) {
                          if (v != null) {
                            setState(() => _pickDow = v);
                          }
                        },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _pickTimeOfDay(
                            current: _pickTime,
                            onPicked: (t) => setState(() => _pickTime = t),
                          ),
                  child: Text(
                    PickemMessages.formatTimeOfDay(
                      _pickTime.hour,
                      _pickTime.minute,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            PickemMessages.leagueCloseDefault,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  // ignore: deprecated_member_use
                  value: _closeDow,
                  decoration: const InputDecoration(
                    labelText: 'Wochentag',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (var i = 1; i <= 7; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(PickemMessages.weekdayName(i)),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) {
                          if (v != null) {
                            setState(() => _closeDow = v);
                          }
                        },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _pickTimeOfDay(
                            current: _closeTime,
                            onPicked: (t) => setState(() => _closeTime = t),
                          ),
                  child: Text(
                    PickemMessages.formatTimeOfDay(
                      _closeTime.hour,
                      _closeTime.minute,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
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
