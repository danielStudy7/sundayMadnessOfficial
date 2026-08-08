import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/utils/open_external_url.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';

/// AppBar-Menü der angemeldeten Screens (Abmelden, Konto löschen, Rechtliches).
class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key});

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

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Konto',
      onSelected: (value) {
        switch (value) {
          case 'privacy':
            unawaited(openExternalUrl(context, AppConstants.privacyPolicyUrl));
          case 'terms':
            unawaited(
              openExternalUrl(context, AppConstants.termsOfServiceUrl),
            );
          case 'delete':
            unawaited(_confirmDeleteAccount(context, ref));
          case 'logout':
            unawaited(_signOut(context, ref));
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'privacy',
          child: Text('Datenschutz'),
        ),
        PopupMenuItem(
          value: 'terms',
          child: Text('Nutzungsbedingungen'),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: Text('Konto löschen'),
        ),
        PopupMenuItem(
          value: 'logout',
          child: Text('Abmelden'),
        ),
      ],
    );
  }
}
