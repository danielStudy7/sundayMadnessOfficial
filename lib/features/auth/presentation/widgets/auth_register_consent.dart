import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/utils/open_external_url.dart';

class AuthRegisterConsent extends StatelessWidget {
  const AuthRegisterConsent({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
    );

    return Semantics(
      checked: value,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text.rich(
                TextSpan(
                  style: theme.textTheme.bodySmall,
                  children: [
                    const TextSpan(
                      text: 'Ich akzeptiere die ',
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
                    const TextSpan(text: ' und habe die '),
                    TextSpan(
                      text: 'Datenschutzerklärung',
                      style: linkStyle,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => openExternalUrl(
                              context,
                              AppConstants.privacyPolicyUrl,
                            ),
                    ),
                    const TextSpan(text: ' gelesen.'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
