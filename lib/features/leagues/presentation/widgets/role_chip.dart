import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/design/app_spacing.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';

/// Rollenanzeige: Owner in Titelgold, Admin in Eis, Mitglied mit Kante.
class RoleChip extends StatelessWidget {
  const RoleChip({required this.role, super.key});

  final MemberRole role;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (role) {
      MemberRole.owner => colorScheme.tertiary,
      MemberRole.admin => colorScheme.secondary,
      MemberRole.member => colorScheme.outline,
    };
    final foreground = role == MemberRole.member
        ? colorScheme.onSurface
        : color;

    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Text(
        LeagueMessages.role(role),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
