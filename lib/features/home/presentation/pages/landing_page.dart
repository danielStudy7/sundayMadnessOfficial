import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/core/utils/open_external_url.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  static const String routePath = AppRoutes.home;
  static const String routeName = 'home';

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) {
      return;
    }
    setState(() => _packageInfo = packageInfo);
  }

  Future<void> _signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthMessages.forFailure(failure))),
      );
    }
  }

  Future<void> _resendVerification() async {
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bestätigungs-E-Mail wurde gesendet.')),
      );
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthMessages.forFailure(failure))),
      );
    }
  }

  Future<void> _confirmDeleteAccount() async {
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

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dein Konto wurde gelöscht.')),
      );
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthMessages.forFailure(failure))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = Env.instance;
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(config.appName),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'privacy':
                  unawaited(openExternalUrl(context, AppConstants.privacyPolicyUrl));
                case 'terms':
                  unawaited(openExternalUrl(context, AppConstants.termsOfServiceUrl));
                case 'delete':
                  unawaited(_confirmDeleteAccount());
                case 'logout':
                  unawaited(_signOut());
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
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (user != null &&
                      !user.emailVerified &&
                      user.hasPasswordProvider)
                    Card(
                      color: theme.colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Bitte bestätige deine E-Mail-Adresse.',
                              style: TextStyle(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Prüfe dein Postfach und klicke auf den Bestätigungslink.',
                              style: TextStyle(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _resendVerification,
                                child: const Text('Erneut senden'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (user != null &&
                      !user.emailVerified &&
                      user.hasPasswordProvider)
                    const SizedBox(height: 16),
                  Text(
                    user != null
                        ? 'Hallo, ${user.displayLabel}!'
                        : 'Willkommen',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.appTagline,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _LandingFeatureCard(
                    icon: Icons.calendar_month_outlined,
                    title: 'Events & Matches',
                    description:
                        'Demnächst: Turniere, Spieltage und Live-Ergebnisse an einem Ort.',
                  ),
                  const SizedBox(height: 12),
                  const _LandingFeatureCard(
                    icon: Icons.groups_outlined,
                    title: 'Community',
                    description:
                        'Demnächst: Teams, Chat und Freundeslisten für deine Crew.',
                  ),
                  const SizedBox(height: 12),
                  const _LandingFeatureCard(
                    icon: Icons.emoji_events_outlined,
                    title: 'Dein Profil',
                    description:
                        'Demnächst: Statistiken, Erfolge und personalisierte Inhalte.',
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.leagues),
                    child: const Text('Zu meinen Ligen'),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Debug · ${config.environment.name} · '
                      'v${_packageInfo?.version ?? '…'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LandingFeatureCard extends StatelessWidget {
  const _LandingFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
