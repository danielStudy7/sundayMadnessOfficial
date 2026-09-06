import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_legal_footer.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.child,
    this.subtitle,
    this.showBackButton = false,
    this.showLegalFooter = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showBackButton;
  final bool showLegalFooter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: showBackButton
          ? AppBar(
              leading: BackButton(
                onPressed: () => Navigator.maybePop(context),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthBrandHeader(title: title, subtitle: subtitle),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: DefaultTextStyle(
                        style: theme.textTheme.bodyMedium!,
                        child: child,
                      ),
                    ),
                  ),
                  if (showLegalFooter) ...[
                    const SizedBox(height: 20),
                    const AuthLegalFooter(),
                  ],
                  const AppCreditsFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
