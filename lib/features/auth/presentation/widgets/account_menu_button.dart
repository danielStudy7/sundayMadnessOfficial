import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_modal.dart';

/// Konto-Menü der angemeldeten Screens (Abmelden, Konto löschen, Rechtliches).
class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({this.child, this.tooltip = 'Konto', super.key});

  final Widget? child;
  final String tooltip;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (failure) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, AuthMessages.forFailure(failure));
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konto löschen?'),
        content: const Text(
          'Dein Konto und alle zugehörigen Daten werden dauerhaft gelöscht. '
          'Diese Aktion kann nicht rückgängig gemacht werden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Konto löschen'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      if (!context.mounted) {
        return;
      }
      _showMessage(context, 'Dein Konto wurde gelöscht.');
    } on AuthFailure catch (failure) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, AuthMessages.forFailure(failure));
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final action = await showAppModal<String>(
      context: context,
      builder: (context) => const _AccountSheet(),
    );
    if (action == null || !context.mounted) {
      return;
    }
    switch (action) {
      case 'export':
        context.push(AppRoutes.dataExport);
      case 'privacy':
        context.push(AppRoutes.privacy);
      case 'licenses':
        context.push(AppRoutes.licenses);
      case 'delete':
        unawaited(_confirmDeleteAccount(context, ref));
      case 'logout':
        unawaited(_signOut(context, ref));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => _open(context, ref),
        borderRadius: BorderRadius.circular(20),
        child:
            child ??
            const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.person_outline),
            ),
      ),
    );
  }
}

class _AccountSheet extends ConsumerWidget {
  const _AccountSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Konto', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (user != null) ...[
            Text(user.displayLabel, style: theme.textTheme.titleMedium),
            if (user.email != null)
              Text(user.email!, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
          ],
          _AccountAction(
            label: 'Meine Daten exportieren',
            onTap: () => Navigator.pop(context, 'export'),
          ),
          _AccountAction(
            label: 'Datenschutz',
            onTap: () => Navigator.pop(context, 'privacy'),
          ),
          _AccountAction(
            label: 'Lizenzen',
            onTap: () => Navigator.pop(context, 'licenses'),
          ),
          _AccountAction(
            label: 'Abmelden',
            onTap: () => Navigator.pop(context, 'logout'),
          ),
          _AccountAction(
            label: 'Konto löschen',
            destructive: true,
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurface;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}
