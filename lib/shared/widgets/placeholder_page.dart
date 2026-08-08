import 'package:flutter/material.dart';

/// Einheitliches Gerüst für noch nicht implementierte Screens (M1).
/// Wird Feature für Feature durch echte Inhalte ersetzt.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required this.title,
    required this.icon,
    required this.description,
    this.details = const [],
    this.actions = const [],
    this.appBarActions = const [],
    super.key,
  });

  final String title;
  final IconData icon;
  final String description;

  /// Kontextzeilen, z. B. Routen-Parameter wie Liga- oder Manager-ID.
  final List<({String label, String value})> details;

  /// Navigationsziele, die von diesem Screen aus erreichbar sind.
  final List<Widget> actions;

  /// AppBar-Aktionen, z. B. das Konto-Menü mit Logout.
  final List<Widget> appBarActions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: appBarActions),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(icon, size: 56, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Card(
                      child: Column(
                        children: [
                          for (final detail in details)
                            ListTile(
                              dense: true,
                              title: Text(detail.label),
                              trailing: Text(
                                detail.value,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    for (final action in actions) ...[
                      action,
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
