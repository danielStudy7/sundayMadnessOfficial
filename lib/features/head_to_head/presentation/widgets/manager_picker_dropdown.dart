import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';

/// Dropdown zur Auswahl eines Managers; [excludeId] blendet den anderen aus.
class ManagerPickerDropdown extends StatelessWidget {
  const ManagerPickerDropdown({
    required this.label,
    required this.managers,
    required this.value,
    required this.onChanged,
    this.excludeId,
    super.key,
  });

  final String label;
  final List<HeadToHeadManager> managers;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? excludeId;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final manager in managers)
        if (manager.id != excludeId)
          DropdownMenuItem<String>(
            value: manager.id,
            child: Text(manager.displayName),
          ),
    ];

    final effectiveValue =
        value != null && items.any((item) => item.value == value)
            ? value
            : null;

    return DropdownButtonFormField<String>(
      key: ValueKey<String?>('h2h-$label-$effectiveValue-$excludeId'),
      initialValue: effectiveValue,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
      ),
      isExpanded: true,
      items: items,
      onChanged: onChanged,
    );
  }
}
