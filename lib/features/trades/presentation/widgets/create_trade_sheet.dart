import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/create_trade_input.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/nfl_player.dart';
import 'package:sunday_madness_official/features/trades/domain/entities/trade_manager_option.dart';
import 'package:sunday_madness_official/features/trades/domain/failures/trade_failure.dart';
import 'package:sunday_madness_official/features/trades/presentation/providers/trades_providers.dart';
import 'package:sunday_madness_official/features/trades/presentation/utils/trade_messages.dart';
import 'package:sunday_madness_official/features/trades/presentation/widgets/trade_error_view.dart';

/// Dialog zum Erfassen eines Trades (zwei Manager + Items je Richtung).
///
/// Kein [DropdownButton] im Sheet — dessen Overlay friert in Modal-Sheets ein.
class CreateTradeSheet extends ConsumerStatefulWidget {
  const CreateTradeSheet({
    required this.seasonId,
    required this.seasonYear,
    super.key,
  });

  final String seasonId;
  final int seasonYear;

  static Future<bool?> show(
    BuildContext context, {
    required String seasonId,
    required int seasonYear,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.92;
        return SizedBox(
          height: height,
          child: CreateTradeSheet(
            seasonId: seasonId,
            seasonYear: seasonYear,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<CreateTradeSheet> createState() => _CreateTradeSheetState();
}

class _CreateTradeSheetState extends ConsumerState<CreateTradeSheet> {
  final _noteController = TextEditingController();
  final _weekController = TextEditingController();

  String? _managerAId;
  String? _managerBId;
  DateTime? _executedAt;
  var _saving = false;
  String? _formError;

  final _itemsAtoB = <_DraftItem>[_DraftItem()];
  final _itemsBtoA = <_DraftItem>[_DraftItem()];

  @override
  void dispose() {
    _noteController.dispose();
    _weekController.dispose();
    for (final item in [..._itemsAtoB, ..._itemsBtoA]) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _executedAt ?? now,
      firstDate: DateTime(widget.seasonYear - 1, 1, 1),
      lastDate: DateTime(widget.seasonYear + 1, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _executedAt = picked);
    }
  }

  Future<void> _pickManager({
    required String label,
    required List<TradeManagerOption> managers,
    required String? excludeId,
    required ValueChanged<String> onPicked,
  }) async {
    final options = [
      for (final m in managers)
        if (m.id != excludeId) m,
    ];
    if (options.isEmpty) {
      return;
    }

    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text(label),
          children: [
            for (final m in options)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, m.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(m.displayName),
                ),
              ),
          ],
        );
      },
    );

    if (selected != null && mounted) {
      onPicked(selected);
    }
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }

    final managerA = _managerAId;
    final managerB = _managerBId;
    if (managerA == null || managerB == null || managerA == managerB) {
      setState(() {
        _formError = 'Bitte zwei unterschiedliche Manager wählen.';
      });
      return;
    }

    final aToB = _validItems(_itemsAtoB);
    final bToA = _validItems(_itemsBtoA);
    if (aToB.isEmpty || bToA.isEmpty) {
      setState(() {
        _formError =
            'Beide Richtungen brauchen mindestens einen Spielernamen '
            '(A→B und B→A).';
      });
      return;
    }

    final weekText = _weekController.text.trim();
    final week = weekText.isEmpty ? null : int.tryParse(weekText);
    if (weekText.isNotEmpty && week == null) {
      setState(() => _formError = 'Woche muss eine Zahl sein.');
      return;
    }

    final input = CreateTradeInput(
      seasonId: widget.seasonId,
      week: week,
      executedAt: _executedAt,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      items: [
        for (final item in aToB)
          CreateTradeItemInput(
            fromManagerId: managerA,
            toManagerId: managerB,
            playerName: item.nameController.text.trim(),
            pointsAfter: _parsePoints(item.pointsController.text),
          ),
        for (final item in bToA)
          CreateTradeItemInput(
            fromManagerId: managerB,
            toManagerId: managerA,
            playerName: item.nameController.text.trim(),
            pointsAfter: _parsePoints(item.pointsController.text),
          ),
      ],
    );

    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await ref.read(tradesRepositoryProvider).createTrade(input);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on TradeFailure catch (failure) {
      setState(() => _formError = TradeMessages.forFailure(failure));
    } catch (error) {
      setState(
        () => _formError = TradeMessages.forFailure(
          TradeUnknownFailure(error.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  static double? _parsePoints(String raw) {
    final trimmed = raw.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) {
      return null;
    }
    return double.tryParse(trimmed);
  }

  List<_DraftItem> _validItems(List<_DraftItem> items) {
    return [
      for (final item in items)
        if (item.nameController.text.trim().isNotEmpty) item,
    ];
  }

  String _managerLabel(
    List<TradeManagerOption> managers,
    String? id,
  ) {
    if (id == null) {
      return 'Bitte wählen';
    }
    for (final m in managers) {
      if (m.id == id) {
        return m.displayName;
      }
    }
    return 'Bitte wählen';
  }

  @override
  Widget build(BuildContext context) {
    final managersAsync =
        ref.watch(tradeSeasonManagersProvider(widget.seasonId));
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Schließen',
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    'Trade erfassen · ${widget.seasonYear}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    // Theme nutzt Size.fromHeight → Breite Infinity; in Row unbegrenzt.
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Speichern'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: managersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => TradeErrorView(
                error: error,
                onRetry: () => ref.invalidate(
                  tradeSeasonManagersProvider(widget.seasonId),
                ),
              ),
              data: (managers) {
                if (managers.length < 2) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Für diese Saison braucht es mindestens zwei Manager '
                        'mit Season-Eintrag.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 32 + bottomInset),
                  children: [
                    if (_formError != null) ...[
                      Material(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _formError!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _ManagerPickerTile(
                      label: 'Manager A',
                      valueLabel: _managerLabel(managers, _managerAId),
                      onTap: () => _pickManager(
                        label: 'Manager A',
                        managers: managers,
                        excludeId: _managerBId,
                        onPicked: (id) => setState(() {
                          _managerAId = id;
                          _formError = null;
                        }),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ManagerPickerTile(
                      label: 'Manager B',
                      valueLabel: _managerLabel(managers, _managerBId),
                      onTap: () => _pickManager(
                        label: 'Manager B',
                        managers: managers,
                        excludeId: _managerAId,
                        onPicked: (id) => setState(() {
                          _managerBId = id;
                          _formError = null;
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weekController,
                            decoration: const InputDecoration(
                              labelText: 'Woche (optional)',
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.event_outlined),
                            label: Text(
                              _executedAt == null
                                  ? 'Datum'
                                  : '${_executedAt!.day.toString().padLeft(2, '0')}.'
                                      '${_executedAt!.month.toString().padLeft(2, '0')}.'
                                      '${_executedAt!.year}',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Notiz (optional)',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    _ItemSection(
                      title: 'A → B (empfängt B)',
                      items: _itemsAtoB,
                      onAdd: () =>
                          setState(() => _itemsAtoB.add(_DraftItem())),
                      onRemove: (index) {
                        setState(() {
                          _itemsAtoB[index].dispose();
                          _itemsAtoB.removeAt(index);
                          if (_itemsAtoB.isEmpty) {
                            _itemsAtoB.add(_DraftItem());
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    _ItemSection(
                      title: 'B → A (empfängt A)',
                      items: _itemsBtoA,
                      onAdd: () =>
                          setState(() => _itemsBtoA.add(_DraftItem())),
                      onRemove: (index) {
                        setState(() {
                          _itemsBtoA[index].dispose();
                          _itemsBtoA.removeAt(index);
                          if (_itemsBtoA.isEmpty) {
                            _itemsBtoA.add(_DraftItem());
                          }
                        });
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ManagerPickerTile extends StatelessWidget {
  const _ManagerPickerTile({
    required this.label,
    required this.valueLabel,
    required this.onTap,
  });

  final String label;
  final String valueLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          valueLabel,
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _ItemSection extends StatelessWidget {
  const _ItemSection({
    required this.title,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final List<_DraftItem> items;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Spieler'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PlayerItemRow(
              item: items[i],
              canRemove: items.length > 1,
              onRemove: () => onRemove(i),
            ),
          ),
      ],
    );
  }
}

class _PlayerItemRow extends ConsumerStatefulWidget {
  const _PlayerItemRow({
    required this.item,
    required this.canRemove,
    required this.onRemove,
  });

  final _DraftItem item;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  ConsumerState<_PlayerItemRow> createState() => _PlayerItemRowState();
}

class _PlayerItemRowState extends ConsumerState<_PlayerItemRow> {
  var _suggestions = const <NflPlayer>[];
  var _searchGen = 0;

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      setState(() => _suggestions = const []);
      return;
    }
    final gen = ++_searchGen;
    try {
      final results =
          await ref.read(tradesRepositoryProvider).searchPlayers(trimmed);
      if (!mounted || gen != _searchGen) {
        return;
      }
      setState(() => _suggestions = results);
    } on Object {
      if (mounted && gen == _searchGen) {
        setState(() => _suggestions = const []);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: widget.item.nameController,
                decoration: const InputDecoration(
                  labelText: 'Spieler',
                  hintText: 'Name suchen oder neu anlegen',
                ),
                onChanged: _search,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextField(
                controller: widget.item.pointsController,
                decoration: const InputDecoration(
                  labelText: 'Pkt danach',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            if (widget.canRemove)
              IconButton(
                tooltip: 'Entfernen',
                onPressed: widget.onRemove,
                icon: const Icon(Icons.remove_circle_outline),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
        if (_suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final player in _suggestions.take(6))
                  ActionChip(
                    label: Text(player.name),
                    onPressed: () {
                      widget.item.nameController.text = player.name;
                      setState(() => _suggestions = const []);
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DraftItem {
  _DraftItem();

  final nameController = TextEditingController();
  final pointsController = TextEditingController();

  void dispose() {
    nameController.dispose();
    pointsController.dispose();
  }
}
