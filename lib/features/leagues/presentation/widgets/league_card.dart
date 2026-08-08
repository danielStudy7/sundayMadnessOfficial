import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_membership.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/role_chip.dart';

/// Eine Liga in der Übersicht: Name, Plattform, eigene Rolle, Mitgliederzahl.
class LeagueCard extends StatelessWidget {
  const LeagueCard({
    required this.membership,
    required this.onOpen,
    required this.onOpenMembers,
    super.key,
  });

  final LeagueMembership membership;
  final VoidCallback onOpen;
  final VoidCallback onOpenMembers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final league = membership.league;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      league.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  RoleChip(role: membership.role),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${LeagueMessages.platform(league.platform)} · '
                '${LeagueMessages.memberCount(membership.memberCount)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: onOpenMembers,
                      icon: const Icon(Icons.group_outlined, size: 18),
                      label: const Text('Mitglieder'),
                    ),
                    TextButton.icon(
                      onPressed: onOpen,
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: const Text('Öffnen'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
