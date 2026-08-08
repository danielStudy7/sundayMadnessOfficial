import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/achievement_def.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/award_season_option.dart';
import 'package:sunday_madness_official/features/achievements/domain/failures/achievement_failure.dart';
import 'package:sunday_madness_official/features/achievements/presentation/providers/achievements_providers.dart';
import 'package:sunday_madness_official/features/achievements/presentation/utils/achievement_messages.dart';

/// Dialog: Badge aus Katalog wählen und optional einer Saison zuordnen.
class AwardBadgeDialog extends ConsumerStatefulWidget {
  const AwardBadgeDialog({required this.managerId, super.key});

  final String managerId;

  static Future<bool?> show(BuildContext context, {required String managerId}) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AwardBadgeDialog(managerId: managerId),
    );
  }

  @override
  ConsumerState<AwardBadgeDialog> createState() => _AwardBadgeDialogState();
}

class _AwardBadgeDialogState extends ConsumerState<AwardBadgeDialog> {
  String? _achievementId;
  String? _seasonId;
  var _saving = false;

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final achievementId = _achievementId;
    if (achievementId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AchievementMessages.forFailure(const AchievementValidationFailure()),
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(achievementsRepositoryProvider).awardBadge(
            managerId: widget.managerId,
            achievementId: achievementId,
            seasonId: _seasonId,
          );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on AchievementFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AchievementMessages.forFailure(failure))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AchievementMessages.forFailure(const AchievementUnknownFailure()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(achievementCatalogProvider);
    final seasonsAsync = ref.watch(awardableSeasonsProvider);

    return AlertDialog(
      title: const Text('Badge verleihen'),
      content: SizedBox(
        width: 420,
        child: catalogAsync.when(
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text(
            error is AchievementFailure
                ? AchievementMessages.forFailure(error)
                : AchievementMessages.forFailure(
                    const AchievementUnknownFailure(),
                  ),
          ),
          data: (catalog) {
            if (catalog.isEmpty) {
              return const Text(
                'Kein Achievement-Katalog. Bitte Seed-Migration prüfen.',
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey<String?>('ach-$_achievementId'),
                  initialValue: _achievementId,
                  decoration: const InputDecoration(labelText: 'Badge'),
                  items: [
                    for (final a in catalog)
                      DropdownMenuItem(
                        value: a.id,
                        child: Text(_achievementLabel(a)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _achievementId = value),
                ),
                const SizedBox(height: 12),
                seasonsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (seasons) => _SeasonDropdown(
                    seasons: seasons,
                    value: _seasonId,
                    onChanged: (value) => setState(() => _seasonId = value),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Verleihen'),
        ),
      ],
    );
  }

  static String _achievementLabel(AchievementDef a) {
    final cat = AchievementMessages.categoryLabel(a.category);
    return '${a.name} ($cat)';
  }
}

class _SeasonDropdown extends StatelessWidget {
  const _SeasonDropdown({
    required this.seasons,
    required this.value,
    required this.onChanged,
  });

  final List<AwardSeasonOption> seasons;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      key: ValueKey<String?>('season-$value'),
      initialValue: value,
      decoration: const InputDecoration(
        labelText: 'Saison (optional)',
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Keine / Karriere'),
        ),
        for (final season in seasons)
          DropdownMenuItem<String?>(
            value: season.id,
            child: Text(season.label),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
