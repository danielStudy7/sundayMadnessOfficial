import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invite_status.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';

/// Eine Einladung mit Token zum Kopieren/Teilen. Nur owner/admin sehen sie.
class InvitationTile extends StatelessWidget {
  const InvitationTile({
    required this.invitation,
    required this.leagueName,
    required this.onRevoke,
    super.key,
  });

  final LeagueInvitation invitation;
  final String leagueName;
  final VoidCallback onRevoke;

  String get _shareText => LeagueMessages.invitationShareText(
        leagueName: leagueName,
        token: invitation.token,
        role: invitation.role,
      );

  Future<void> _copyToken(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: invitation.token));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Einladungscode kopiert.')),
    );
  }

  Future<void> _share() async {
    await SharePlus.instance.share(
      ShareParams(
        text: _shareText,
        subject: 'Einladung zu "$leagueName"',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = invitation.effectiveStatus;
    final isOpen = status == InviteStatus.pending;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    invitation.email ?? 'Einladung ohne E-Mail',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  LeagueMessages.inviteStatus(status),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isOpen
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: onRevoke,
                  tooltip: 'Einladung zurückziehen',
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text(
              'Rolle: ${LeagueMessages.role(invitation.role)} · '
              'gültig bis ${LeagueMessages.date(invitation.expiresAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (isOpen) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(
                  invitation.token,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _copyToken(context),
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Kopieren'),
                  ),
                  TextButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.ios_share, size: 18),
                    label: const Text('Teilen'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
