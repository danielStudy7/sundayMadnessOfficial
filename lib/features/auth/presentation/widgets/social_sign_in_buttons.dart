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

  /// Nur auf Apple-Plattformen steht der Apple-Login oben. Im Browser wird er
  /// gar nicht angeboten (siehe [build]) — `defaultTargetPlatform` meldet dort
  /// auf einem Mac ebenfalls `macOS`.
  bool get _isApplePlatform =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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

    // Im Web ist Sign in with Apple nicht konfiguriert (dafür bräuchte es eine
    // Service-ID und eine Return-URL bei Apple). Den Button dort anzuzeigen
    // würde nur in einen Fehler laufen.
    if (kIsWeb) {
      return googleButton;
    }

    final appleButton = Semantics(
      button: true,
      label: appleLabel,
      child: SignInWithAppleButton(
        onPressed: isLoading ? null : onApplePressed,
        style: theme.brightness == Brightness.dark
            ? SignInWithAppleButtonStyle.white
            : SignInWithAppleButtonStyle.black,
        borderRadius: BorderRadius.circular(12),
        height: 48,
        text: appleLabel,
      ),
    );

    // Apple HIG: Sign in with Apple neben anderen Drittanbieter-Logins anbieten.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isApplePlatform) ...[
          appleButton,
          const SizedBox(height: 12),
          googleButton,
        ] else ...[
          googleButton,
          const SizedBox(height: 12),
          appleButton,
        ],
      ],
    );
  }
}
