import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/shared/widgets/route_line.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sunday',
            style: theme.textTheme.displayMedium?.copyWith(fontSize: 56),
          ),
          Text(
            'Madness',
            style: theme.textTheme.displayMedium?.copyWith(
              fontSize: 56,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          const RouteLine(width: 140, height: 36),
          const SizedBox(height: 20),
          Text(title, style: AppTypography.pageTitle(context)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
