import 'package:flutter/material.dart';

class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    required this.onGooglePressed,
    required this.onApplePressed,
    required this.isLoading,
    super.key,
  });

  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: isLoading ? null : onGooglePressed,
          icon: const Icon(Icons.g_mobiledata, size: 28),
          label: const Text('Mit Google anmelden'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: isLoading ? null : onApplePressed,
          icon: const Icon(Icons.apple),
          label: const Text('Mit Apple anmelden'),
        ),
      ],
    );
  }
}
