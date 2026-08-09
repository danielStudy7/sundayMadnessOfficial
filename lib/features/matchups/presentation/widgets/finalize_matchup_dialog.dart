import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';

class FinalizeMatchupDialog extends StatefulWidget {
  const FinalizeMatchupDialog({required this.matchup, super.key});

  final SpieltagMatchup matchup;

  static Future<({double home, double away})?> show(
    BuildContext context, {
    required SpieltagMatchup matchup,
  }) {
    return showDialog<({double home, double away})>(
      context: context,
      builder: (_) => FinalizeMatchupDialog(matchup: matchup),
    );
  }

  @override
  State<FinalizeMatchupDialog> createState() => _FinalizeMatchupDialogState();
}

class _FinalizeMatchupDialogState extends State<FinalizeMatchupDialog> {
  late final TextEditingController _homeController;
  late final TextEditingController _awayController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _homeController = TextEditingController(
      text: widget.matchup.homePoints > 0
          ? MatchupMessages.formatPts(widget.matchup.homePoints)
          : '',
    );
    _awayController = TextEditingController(
      text: widget.matchup.awayPoints > 0
          ? MatchupMessages.formatPts(widget.matchup.awayPoints)
          : '',
    );
  }

  @override
  void dispose() {
    _homeController.dispose();
    _awayController.dispose();
    super.dispose();
  }

  void _submit() {
    final home = double.tryParse(_homeController.text.trim().replaceAll(',', '.'));
    final away = double.tryParse(_awayController.text.trim().replaceAll(',', '.'));
    if (home == null || away == null || home < 0 || away < 0) {
      setState(() => _error = 'Bitte gültige Punktzahlen (≥ 0) eingeben.');
      return;
    }
    Navigator.pop(context, (home: home, away: away));
  }

  @override
  Widget build(BuildContext context) {
    final matchup = widget.matchup;
    return AlertDialog(
      title: const Text(MatchupMessages.enterResult),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _homeController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: matchup.homeName,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _awayController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: matchup.awayName,
            ),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Finalisieren'),
        ),
      ],
    );
  }
}
