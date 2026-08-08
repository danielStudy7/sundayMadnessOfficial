import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';

/// Rollenanzeige: Owner in Trophy-Amber, Admin in Primärfarbe, Mitglied neutral.
class RoleChip extends StatelessWidget {
  const RoleChip({required this.role, super.key});

  final MemberRole role;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (role) {
      MemberRole.owner => (colorScheme.secondary, colorScheme.onSecondary),
      MemberRole.admin => (colorScheme.primary, colorScheme.onPrimary),
      MemberRole.member => (
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        LeagueMessages.role(role),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
