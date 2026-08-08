import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/season_trade.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_detail.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_item_points_update.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';

/// Dialog: `points_after` je Trade-Item nachträglich setzen.
class EditTradePointsDialog extends ConsumerStatefulWidget {
  const EditTradePointsDialog({required this.trade, super.key});

  final SeasonTrade trade;

  static Future<bool?> show(BuildContext context, {required SeasonTrade trade}) {
    return showDialog<bool>(
      context: context,
      builder: (context) => EditTradePointsDialog(trade: trade),
    );
  }

  @override
  ConsumerState<EditTradePointsDialog> createState() =>
      _EditTradePointsDialogState();
}

class _EditTradePointsDialogState extends ConsumerState<EditTradePointsDialog> {
  late final Map<String, TextEditingController> _controllers;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final item in widget.trade.items)
        item.id: TextEditingController(
          text: item.pointsAfter == null
              ? ''
              : _formatInitial(item.pointsAfter!),
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _formatInitial(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  static bool _samePoints(double? a, double? b) {
    if (a == null && b == null) {
      return true;
    }
    if (a == null || b == null) {
      return false;
    }
    return (a - b).abs() < 0.0001;
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }

    final updates = <TradeItemPointsUpdate>[];
    for (final item in widget.trade.items) {
      final raw = _controllers[item.id]?.text.trim() ?? '';
      final points =
          raw.isEmpty ? null : double.tryParse(raw.replaceAll(',', '.'));
      if (raw.isNotEmpty && points == null) {
        setState(() {
          _error = 'Ungültige Zahl bei ${item.playerName}.';
        });
        return;
      }
      if (!_samePoints(points, item.pointsAfter)) {
        updates.add(
          TradeItemPointsUpdate(itemId: item.id, pointsAfter: points),
        );
      }
    }

    if (updates.isEmpty) {
      Navigator.pop(context, false);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(tradesRepositoryProvider).updateTradeItemPoints(updates);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on TradeFailure catch (failure) {
      setState(() => _error = TradeMessages.forFailure(failure));
    } catch (error) {
      setState(
        () => _error = TradeMessages.forFailure(
          TradeUnknownFailure(error.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.trade.items;

    return AlertDialog(
      title: const Text('Punkte bearbeiten'),
      content: SizedBox(
        width: 420,
        child: items.isEmpty
            ? const Text('Dieser Trade hat keine Spieler.')
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Punkte nach dem Trade je Spieler — daraus ergibt sich '
                      'der Trade-Sieger.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    for (final item in items) ...[
                      _PointsField(
                        item: item,
                        controller: _controllers[item.id]!,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: _saving || items.isEmpty ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Speichern'),
        ),
      ],
    );
  }
}

class _PointsField extends StatelessWidget {
  const _PointsField({
    required this.item,
    required this.controller,
  });

  final TradeItemDetail item;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              item.playerName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Pkt',
              isDense: true,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
      ],
    );
  }
}
