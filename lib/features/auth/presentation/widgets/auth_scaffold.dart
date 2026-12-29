import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_legal_footer.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';
import 'package:sunday_madness_official/shared/widgets/yard_field.dart';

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
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = AppBreakpoints.isExpanded(constraints.maxWidth);
            final form = _AuthForm(
              title: title,
              subtitle: subtitle,
              showBackButton: showBackButton,
              showLegalFooter: showLegalFooter,
              maxWidth: wide
                  ? 440
                  : (AppBreakpoints.isMediumOrUp(constraints.maxWidth)
                        ? 500
                        : 350),
              child: child,
            );

            if (!wide) {
              return form;
            }

            return Row(
              children: [
                Expanded(
                  child: YardField(
                    borderRadius: 0,
                    padding: const EdgeInsets.all(48),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AuthBrandHeader(title: title, subtitle: subtitle),
                    ),
                  ),
                ),
                Expanded(child: form),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  const _AuthForm({
    required this.title,
    required this.child,
    required this.maxWidth,
    required this.showBackButton,
    required this.showLegalFooter,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final double maxWidth;
  final bool showBackButton;
  final bool showLegalFooter;

  @override
  Widget build(BuildContext context) {
    final wide = AppBreakpoints.isExpanded(MediaQuery.sizeOf(context).width);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showBackButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Zurück',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
              if (!wide) AuthBrandHeader(title: title, subtitle: subtitle),
              if (!wide) const SizedBox(height: 28),
              child,
              if (showLegalFooter) ...[
                const SizedBox(height: 20),
                const AuthLegalFooter(),
              ],
              const AppCreditsFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
