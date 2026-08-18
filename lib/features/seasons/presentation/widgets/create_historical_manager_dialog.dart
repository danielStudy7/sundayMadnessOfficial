import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_manager_option.dart';
import 'package:sunday_madness_official/features/seasons/domain/failures/season_failure.dart';
import 'package:sunday_madness_official/features/seasons/presentation/providers/seasons_providers.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_messages.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_validators.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Dialog zum Anlegen eines historischen Managers (ohne Login).
class CreateHistoricalManagerDialog extends ConsumerStatefulWidget {
  const CreateHistoricalManagerDialog({super.key});

  static Future<SeasonManagerOption?> show(BuildContext context) {
    return showDialog<SeasonManagerOption>(
      context: context,
      builder: (context) => const CreateHistoricalManagerDialog(),
    );
  }

  @override
  ConsumerState<CreateHistoricalManagerDialog> createState() =>
      _CreateHistoricalManagerDialogState();
}

class _CreateHistoricalManagerDialogState
    extends ConsumerState<CreateHistoricalManagerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final manager = await ref
          .read(seasonsRepositoryProvider)
          .createHistoricalManager(_nameController.text);
      if (mounted) {
        Navigator.pop(context, manager);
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(SeasonMessages.createManager),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Anzeigename',
              ),
              validator: SeasonManagerNameValidator.validate,
              enabled: !_saving,
              onFieldSubmitted: (_) => _save(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const AppLoadingIndicator.small()
              : const Text(SeasonMessages.save),
        ),
      ],
    );
  }
}
