import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';

/// Avatar mit Korallenring — öffnet das Konto-Menü.
class AccountAvatarButton extends ConsumerWidget {
  const AccountAvatarButton({this.showName = false, super.key});

  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final label = user?.displayLabel ?? '?';
    final initial = label.isEmpty ? '?' : label.substring(0, 1).toUpperCase();
    final scheme = Theme.of(context).colorScheme;

    final avatar = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Text(initial, style: Theme.of(context).textTheme.titleMedium),
    );

    return AccountMenuButton(
      tooltip: 'Konto',
      child: showName
          ? Row(
              children: [
                avatar,
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            )
          : avatar,
    );
  }
}
