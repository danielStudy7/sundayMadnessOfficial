import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/utils/open_external_url.dart';

class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
    );

    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        children: [
          const TextSpan(
            text: 'Mit der Nutzung stimmst du unseren ',
          ),
          TextSpan(
            text: 'Nutzungsbedingungen',
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => openExternalUrl(
                    context,
                    AppConstants.termsOfServiceUrl,
                  ),
          ),
          const TextSpan(text: ' und der '),
          TextSpan(
            text: 'Datenschutzerklärung',
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => openExternalUrl(
                    context,
                    AppConstants.privacyPolicyUrl,
                  ),
          ),
          const TextSpan(text: ' zu.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
