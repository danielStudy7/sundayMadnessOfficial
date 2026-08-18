import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/create_historical_manager_dialog.dart';
import 'package:sunday_madness_official/features/seasons/presentation/widgets/season_error_view.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Wählt einen noch nicht zugeordneten Manager für die Saison.
class AddParticipantSheet extends ConsumerStatefulWidget {
  const AddParticipantSheet({
    required this.leagueId,
    required this.seasonId,
    required this.existingManagerIds,
    super.key,
  });

  final String leagueId;
  final String seasonId;
  final Set<String> existingManagerIds;

  static Future<bool?> show(
    BuildContext context, {
    required String leagueId,
    required String seasonId,
    required Set<String> existingManagerIds,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.75;
        return SizedBox(
          height: height,
          child: AddParticipantSheet(
            leagueId: leagueId,
            seasonId: seasonId,
            existingManagerIds: existingManagerIds,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<AddParticipantSheet> createState() =>
      _AddParticipantSheetState();
}

class _AddParticipantSheetState extends ConsumerState<AddParticipantSheet> {
  var _saving = false;
  String? _error;

  Future<void> _add(SeasonManagerOption manager) async {
    if (_saving) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(seasonsRepositoryProvider).addParticipant(
            seasonId: widget.seasonId,
            managerId: manager.id,
          );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on SeasonFailure catch (failure) {
      setState(() => _error = SeasonMessages.forFailure(failure));
    } catch (_) {
      setState(
        () => _error = SeasonMessages.forFailure(const SeasonUnknownFailure()),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _createManager() async {
    final created = await CreateHistoricalManagerDialog.show(context);
    if (created == null || !mounted) {
      return;
    }
    ref.invalidate(eligibleManagersProvider(widget.leagueId));
    await _add(created);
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
                  SeasonMessages.addParticipant,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                onPressed: _saving ? null : _createManager,
                child: const Text(SeasonMessages.createManager),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Expanded(
          child: managersAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => SeasonErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(eligibleManagersProvider(widget.leagueId)),
            ),
            data: (managers) {
              final available = [
                for (final manager in managers)
                  if (!widget.existingManagerIds.contains(manager.id)) manager,
              ];
              if (available.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Alle bekannten Manager sind bereits Teilnehmer. '
                    'Lege einen historischen Manager an.',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                itemCount: available.length,
                itemBuilder: (context, index) {
                  final manager = available[index];
                  return ListTile(
                    enabled: !_saving,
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
                    trailing: const Icon(Icons.add),
                    onTap: () => _add(manager),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
