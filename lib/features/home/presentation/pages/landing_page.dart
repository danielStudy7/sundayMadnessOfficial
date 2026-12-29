import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';
import 'package:sunday_madness_official/shared/widgets/hub_page_layout.dart';
import 'package:sunday_madness_official/shared/widgets/yard_field.dart';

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AuthMessages.forFailure(failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = Env.instance;
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return HubPageLayout(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null && !user.emailVerified && user.hasPasswordProvider)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.tertiary),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Bitte bestätige deine E-Mail-Adresse.',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Prüfe dein Postfach und klicke auf den Bestätigungslink.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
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
            if (user != null && !user.emailVerified && user.hasPasswordProvider)
              const SizedBox(height: 16),
            YardField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user != null
                        ? 'Hallo, ${user.displayLabel}!'
                        : 'Willkommen',
                    style: AppTypography.pageTitle(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.appTagline,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.leagues),
                    child: const Text('Zu meinen Ligen'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = AppBreakpoints.isExpanded(constraints.maxWidth);
                const cards = [
                  _LandingFeatureCard(
                    icon: Icons.calendar_month_outlined,
                    title: 'Events & Matches',
                    description:
                        'Demnächst: Turniere, Spieltage und Live-Ergebnisse an einem Ort.',
                  ),
                  _LandingFeatureCard(
                    icon: Icons.groups_outlined,
                    title: 'Community',
                    description:
                        'Demnächst: Teams, Chat und Freundeslisten für deine Crew.',
                  ),
                  _LandingFeatureCard(
                    icon: Icons.emoji_events_outlined,
                    title: 'Dein Profil',
                    description:
                        'Demnächst: Statistiken, Erfolge und personalisierte Inhalte.',
                  ),
                ];
                if (!wide) {
                  return const Column(
                    children: [
                      _LandingFeatureCard(
                        icon: Icons.calendar_month_outlined,
                        title: 'Events & Matches',
                        description:
                            'Demnächst: Turniere, Spieltage und Live-Ergebnisse an einem Ort.',
                      ),
                      SizedBox(height: 12),
                      _LandingFeatureCard(
                        icon: Icons.groups_outlined,
                        title: 'Community',
                        description:
                            'Demnächst: Teams, Chat und Freundeslisten für deine Crew.',
                      ),
                      SizedBox(height: 12),
                      _LandingFeatureCard(
                        icon: Icons.emoji_events_outlined,
                        title: 'Dein Profil',
                        description:
                            'Demnächst: Statistiken, Erfolge und personalisierte Inhalte.',
                      ),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: cards[i]),
                    ],
                  ],
                );
              },
            ),
            const AppCreditsFooter(),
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
                  Text(title, style: theme.textTheme.titleMedium),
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
