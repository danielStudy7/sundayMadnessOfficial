import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/constants/legal_info.dart';
import 'package:sunday_madness_official/core/router.dart';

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
          Checkbox(value: value, onChanged: onChanged),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text.rich(
                TextSpan(
                  style: theme.textTheme.bodySmall,
                  children: [
                    const TextSpan(text: 'Ich habe die '),
                    TextSpan(
                      text: 'Datenschutzerklärung',
                      style: linkStyle,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => context.push(AppRoutes.privacy),
                    ),
                    TextSpan(
                      text:
                          ' gelesen und bin mindestens '
                          '${LegalInfo.minimumAge} Jahre alt.',
                    ),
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
