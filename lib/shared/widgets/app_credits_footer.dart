import 'package:flutter/material.dart';

/// Dezenter Hinweis auf die Macher, für den unteren Rand von Hub-Seiten.
class AppCreditsFooter extends StatelessWidget {
  const AppCreditsFooter({super.key});

  static const keklordLine = 'Keklord: Datenpfleger und Ideengeber';
  static const dannoLine = 'Danno: AI Entwickler';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        '$keklordLine\n$dannoLine',
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.outline,
          height: 1.5,
          letterSpacing: 0.15,
        ),
      ),
    );
  }
}
