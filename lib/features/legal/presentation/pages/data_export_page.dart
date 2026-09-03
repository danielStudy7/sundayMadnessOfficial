import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';
import 'package:sunday_madness_official/features/legal/presentation/providers/legal_providers.dart';
import 'package:sunday_madness_official/features/legal/presentation/utils/legal_messages.dart';
import 'package:sunday_madness_official/features/legal/presentation/widgets/legal_scaffold.dart';

/// Selbstauskunft nach Art. 15 DSGVO und Datenübertragbarkeit nach Art. 20.
///
/// Das JSON wird geteilt bzw. im Web heruntergeladen; zusätzlich lässt es
/// sich in die Zwischenablage kopieren, damit der Export auch dann klappt,
/// wenn der Browser weder Web Share API noch Downloads erlaubt.
class DataExportPage extends ConsumerStatefulWidget {
  const DataExportPage({super.key});

  static const routeName = 'dataExport';

  @override
  ConsumerState<DataExportPage> createState() => _DataExportPageState();
}

class _DataExportPageState extends ConsumerState<DataExportPage> {
  bool _isLoading = false;
  String? _json;

  String get _fileName {
    final date = DateTime.now().toIso8601String().split('T').first;
    return 'sunday-madness-datenexport-$date.json';
  }

  Future<String?> _loadJson() async {
    if (_json != null) {
      return _json;
    }

    setState(() => _isLoading = true);
    try {
      final json = await ref
          .read(dataExportRepositoryProvider)
          .exportMyDataAsJson();
      if (!mounted) {
        return null;
      }
      setState(() => _json = json);
      return json;
    } on DataExportFailure catch (failure) {
      if (mounted) {
        _showMessage(LegalMessages.forExportFailure(failure));
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _download() async {
    final json = await _loadJson();
    if (json == null || !mounted) {
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(json),
            mimeType: 'application/json',
            name: _fileName,
          ),
        ],
        fileNameOverrides: [_fileName],
        subject: 'Sunday Madness — Datenexport',
      ),
    );
  }

  Future<void> _copy() async {
    final json = await _loadJson();
    if (json == null || !mounted) {
      return;
    }

    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      _showMessage('Datenexport in die Zwischenablage kopiert.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LegalScaffold(
      title: 'Meine Daten',
      children: [
        const LegalSection(
          heading: 'Datenauskunft und Datenübertragbarkeit',
          body:
              'Du kannst jederzeit eine Kopie aller Daten anfordern, die '
              'wir zu dir gespeichert haben — Konto, Managerprofil, '
              'Ligamitgliedschaften, Saisonbilanzen, Duelle, Tipps, '
              'Trade-Votes, Beiträge, Kommentare, Reaktionen und '
              'Auszeichnungen. Der Export ist eine JSON-Datei in einem '
              'gängigen, maschinenlesbaren Format (Art. 15 und 20 DSGVO).',
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: _isLoading ? null : _download,
              icon: _isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined),
              label: const Text('Daten herunterladen'),
            ),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _copy,
              icon: const Icon(Icons.copy_outlined),
              label: const Text('In Zwischenablage'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_json != null)
          Text(
            'Export erstellt (${_json!.length} Zeichen). Du kannst ihn '
            'erneut herunterladen oder kopieren.',
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 8),
        const LegalSection(
          heading: 'Löschung',
          body:
              'Möchtest du dein Konto und die zugehörigen '
              'personenbezogenen Daten löschen, nutze "Konto löschen" im '
              'Kontomenü. Sportliche Ergebnisse deiner Liga bleiben in '
              'anonymisierter Form erhalten, damit die Historie der anderen '
              'Mitglieder nicht zerstört wird.',
        ),
      ],
    );
  }
}
