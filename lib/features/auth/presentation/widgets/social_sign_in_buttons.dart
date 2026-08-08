import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    required this.onGooglePressed,
    required this.onApplePressed,
    required this.isLoading,
    this.googleLabel = 'Mit Google fortfahren',
    this.appleLabel = 'Mit Apple fortfahren',
    super.key,
  });

  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final bool isLoading;
  final String googleLabel;
  final String appleLabel;

  bool get _isApplePlatform =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appleStyle = theme.brightness == Brightness.dark
        ? SignInWithAppleButtonStyle.white
        : SignInWithAppleButtonStyle.black;

    final appleButton = Semantics(
      button: true,
      label: appleLabel,
      child: SignInWithAppleButton(
        onPressed: isLoading ? null : onApplePressed,
        style: appleStyle,
        borderRadius: BorderRadius.circular(12),
        height: 48,
        text: appleLabel,
      ),
    );

    final googleButton = Semantics(
      button: true,
      label: googleLabel,
      child: OutlinedButton(
        onPressed: isLoading ? null : onGooglePressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.g_mobiledata_rounded, size: 28, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(googleLabel, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );

    // Apple HIG: Sign in with Apple neben anderen Drittanbieter-Logins anbieten.
    if (_isApplePlatform) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appleButton,
          const SizedBox(height: 12),
          googleButton,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        googleButton,
        const SizedBox(height: 12),
        appleButton,
      ],
    );
  }
}
