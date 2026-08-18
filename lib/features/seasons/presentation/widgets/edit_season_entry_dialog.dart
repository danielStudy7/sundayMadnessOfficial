import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/season_participant.dart';
import 'package:sunday_madness_official/features/seasons/domain/entities/update_season_entry_input.dart';
import 'package:sunday_madness_official/features/seasons/presentation/utils/season_validators.dart';

/// Dialog zum Bearbeiten einer Tabellenzeile.
class EditSeasonEntryDialog extends StatefulWidget {
  const EditSeasonEntryDialog({required this.participant, super.key});

  final SeasonParticipant participant;

  static Future<UpdateSeasonEntryInput?> show(
    BuildContext context, {
    required SeasonParticipant participant,
  }) {
    return showDialog<UpdateSeasonEntryInput>(
      context: context,
      builder: (context) => EditSeasonEntryDialog(participant: participant),
    );
  }

  @override
  State<EditSeasonEntryDialog> createState() => _EditSeasonEntryDialogState();
}

class _EditSeasonEntryDialogState extends State<EditSeasonEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wins;
  late final TextEditingController _losses;
  late final TextEditingController _ties;
  late final TextEditingController _pf;
  late final TextEditingController _pa;
  late final TextEditingController _regularRank;
  late final TextEditingController _finalRank;
  late var _madePlayoffs = false;

  @override
  void initState() {
    super.initState();
    final p = widget.participant;
    _wins = TextEditingController(text: '${p.wins}');
    _losses = TextEditingController(text: '${p.losses}');
    _ties = TextEditingController(text: '${p.ties}');
    _pf = TextEditingController(text: _fmt(p.pointsFor));
    _pa = TextEditingController(text: _fmt(p.pointsAgainst));
    _regularRank = TextEditingController(
      text: p.regularSeasonRank?.toString() ?? '',
    );
    _finalRank = TextEditingController(text: p.finalRank?.toString() ?? '');
    _madePlayoffs = p.madePlayoffs;
  }

  @override
  void dispose() {
    _wins.dispose();
    _losses.dispose();
    _ties.dispose();
    _pf.dispose();
    _pa.dispose();
    _regularRank.dispose();
    _finalRank.dispose();
    super.dispose();
  }

  String _fmt(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  int? _optionalRank(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return int.tryParse(trimmed);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.pop(
      context,
      UpdateSeasonEntryInput(
        entryId: widget.participant.id,
        wins: SeasonNonNegativeIntValidator.parse(_wins.text)!,
        losses: SeasonNonNegativeIntValidator.parse(_losses.text)!,
        ties: SeasonNonNegativeIntValidator.parse(_ties.text)!,
        pointsFor: SeasonNonNegativeDoubleValidator.parse(_pf.text)!,
        pointsAgainst: SeasonNonNegativeDoubleValidator.parse(_pa.text)!,
        regularSeasonRank: _optionalRank(_regularRank.text),
        finalRank: _optionalRank(_finalRank.text),
        madePlayoffs: _madePlayoffs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.participant.displayName),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _intField(_wins, 'Wins'),
              _intField(_losses, 'Losses'),
              _intField(_ties, 'Ties'),
              _doubleField(_pf, 'Points For'),
              _doubleField(_pa, 'Points Against'),
              _rankField(_regularRank, 'Regular-Season-Rang'),
              _rankField(_finalRank, 'Finaler Rang'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Playoffs'),
                value: _madePlayoffs,
                onChanged: (value) => setState(() => _madePlayoffs = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Speichern'),
        ),
      ],
    );
  }

  Widget _intField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) =>
            SeasonNonNegativeIntValidator.validate(value, label: label),
      ),
    );
  }

  Widget _doubleField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) =>
            SeasonNonNegativeDoubleValidator.validate(value, label: label),
      ),
    );
  }

  Widget _rankField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          final trimmed = value?.trim() ?? '';
          if (trimmed.isEmpty) {
            return null;
          }
          return SeasonNonNegativeIntValidator.validate(trimmed, label: label);
        },
      ),
    );
  }
}
