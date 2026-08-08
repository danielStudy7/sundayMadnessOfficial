import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/role_chip.dart';

/// Mitglied mit Rollenanzeige; owner/admin bekommen zusätzlich das Menü zum
/// Ändern der Rolle und zum Entfernen.
class MemberTile extends StatelessWidget {
  const MemberTile({
    required this.member,
    required this.isCurrentUser,
    required this.canManage,
    required this.onRoleSelected,
    required this.onRemove,
    super.key,
  });

  final LeagueMember member;
  final bool isCurrentUser;
  final bool canManage;
  final ValueChanged<MemberRole> onRoleSelected;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final manager = member.manager;

    final subtitle = <String>[
      if (member.joinedAt != null)
        'Dabei seit ${LeagueMessages.date(member.joinedAt!)}',
      if (!manager.hasLogin) 'Kein Login verknüpft',
    ].join(' · ');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        foregroundImage: manager.avatarUrl == null
            ? null
            : NetworkImage(manager.avatarUrl!),
        child: Text(manager.initial),
      ),
      title: Text(
        isCurrentUser ? '${manager.displayName} (du)' : manager.displayName,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoleChip(role: member.role),
          if (canManage)
            PopupMenuButton<String>(
              tooltip: 'Mitglied verwalten',
              onSelected: (value) {
                if (value == 'remove') {
                  onRemove();
                  return;
                }
                onRoleSelected(MemberRole.fromValue(value));
              },
              itemBuilder: (context) => [
                for (final role in MemberRole.values)
                  PopupMenuItem(
                    value: role.value,
                    enabled: role != member.role,
                    child: Text('Rolle: ${LeagueMessages.role(role)}'),
                  ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'remove',
                  child: Text(
                    isCurrentUser ? 'Liga verlassen' : 'Aus Liga entfernen',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
