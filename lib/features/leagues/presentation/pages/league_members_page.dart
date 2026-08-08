import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_validators.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_invitation.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_member.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/member_role.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/invitation_tile.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/league_error_view.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/member_tile.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Mitglieder einer Liga mit Rollenanzeige. Owner und Admins können zusätzlich
/// Rollen ändern, Mitglieder entfernen und Einladungen erstellen.
class LeagueMembersPage extends ConsumerStatefulWidget {
  const LeagueMembersPage({required this.leagueId, super.key});

  static const String routePath = AppRoutes.leagueMembersPattern;
  static const String routeName = 'league-members';

  final String leagueId;

  @override
  ConsumerState<LeagueMembersPage> createState() => _LeagueMembersPageState();
}

class _LeagueMembersPageState extends ConsumerState<LeagueMembersPage> {
  var _isBusy = false;

  /// Führt eine Mutation aus und lädt danach die betroffenen Provider neu.
  Future<void> _run(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isBusy) {
      return;
    }
    setState(() => _isBusy = true);
    try {
      await action();
      ref
        ..invalidate(leagueMembersProvider(widget.leagueId))
        ..invalidate(leagueInvitationsProvider(widget.leagueId))
        ..invalidate(myLeaguesProvider);

      if (successMessage != null) {
        _showMessage(successMessage);
      }
    } on LeagueFailure catch (failure) {
      _showMessage(LeagueMessages.forFailure(failure));
    } catch (_) {
      _showMessage(LeagueMessages.forFailure(const LeagueUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _changeRole(LeagueMember member, MemberRole role) {
    return _run(
      () => ref.read(leaguesRepositoryProvider).updateMemberRole(
            leagueId: widget.leagueId,
            managerId: member.managerId,
            role: role,
          ),
      successMessage: '${member.manager.displayName} ist jetzt '
          '${LeagueMessages.role(role)}.',
    );
  }

  Future<void> _removeMember(LeagueMember member, {required bool isSelf}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isSelf ? 'Liga verlassen?' : 'Mitglied entfernen?'),
        content: Text(
          isSelf
              ? 'Du verlierst den Zugriff auf diese Liga und ihre Statistiken.'
              : '${member.manager.displayName} verliert den Zugriff auf diese '
                  'Liga. Die Statistiken des Managers bleiben erhalten.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(isSelf ? 'Verlassen' : 'Entfernen'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    var left = false;
    await _run(
      () async {
        await ref.read(leaguesRepositoryProvider).removeMember(
              leagueId: widget.leagueId,
              managerId: member.managerId,
            );
        left = isSelf;
      },
      successMessage:
          isSelf ? 'Du hast die Liga verlassen.' : 'Mitglied entfernt.',
    );

    // Ohne Mitgliedschaft greift `leagues_read` nicht mehr — dieser Screen
    // hätte nichts mehr anzuzeigen.
    if (left && mounted) {
      context.go(AppRoutes.leagues);
    }
  }

  Future<void> _createInvitation() async {
    final result = await showDialog<_InvitationDraft>(
      context: context,
      builder: (context) => const _CreateInvitationDialog(),
    );

    if (result == null) {
      return;
    }

    await _run(
      () => ref.read(leaguesRepositoryProvider).createInvitation(
            leagueId: widget.leagueId,
            role: result.role,
            email: result.email,
          ),
      successMessage: 'Einladung erstellt — Code jetzt teilen.',
    );
  }

  Future<void> _revokeInvitation(LeagueInvitation invitation) {
    return _run(
      () => ref.read(leaguesRepositoryProvider).revokeInvitation(invitation.id),
      successMessage: 'Einladung zurückgezogen.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final leagueId = widget.leagueId;
    final leagueAsync = ref.watch(leagueProvider(leagueId));
    final membersAsync = ref.watch(leagueMembersProvider(leagueId));
    final role = ref.watch(myLeagueRoleProvider(leagueId)).valueOrNull;
    final myManagerId = ref.watch(currentManagerIdProvider).valueOrNull;
    final invitations =
        ref.watch(leagueInvitationsProvider(leagueId)).valueOrNull ??
            const <LeagueInvitation>[];

    final canManage = role?.canManageLeague ?? false;
    final error = leagueAsync.error ?? membersAsync.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(leagueAsync.valueOrNull?.name ?? 'Mitglieder'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: _isBusy ? null : _createInvitation,
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Einladen'),
            )
          : null,
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (error != null) {
              return LeagueErrorView(
                error: error,
                onRetry: () => ref
                  ..invalidate(leagueProvider(leagueId))
                  ..invalidate(leagueMembersProvider(leagueId)),
              );
            }

            final league = leagueAsync.valueOrNull;
            final members = membersAsync.valueOrNull;
            if (league == null || members == null) {
              return const AppLoadingView();
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref
                  ..invalidate(leagueProvider(leagueId))
                  ..invalidate(leagueMembersProvider(leagueId))
                  ..invalidate(leagueInvitationsProvider(leagueId));
                try {
                  await ref.read(leagueMembersProvider(leagueId).future);
                } on Object {
                  // Fehler landen in der LeagueErrorView oben.
                }
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  _LeagueSummary(league: league, memberCount: members.length),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    title: 'Mitglieder',
                    trailing: LeagueMessages.memberCount(members.length),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        for (final member in members)
                          MemberTile(
                            member: member,
                            isCurrentUser: member.managerId == myManagerId,
                            canManage: canManage && !_isBusy,
                            onRoleSelected: (role) => _changeRole(member, role),
                            onRemove: () => _removeMember(
                              member,
                              isSelf: member.managerId == myManagerId,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (canManage) ...[
                    const SizedBox(height: 28),
                    const _SectionTitle(title: 'Einladungen'),
                    const SizedBox(height: 8),
                    if (invitations.isEmpty)
                      _EmptyInvitationsHint(onCreate: _createInvitation)
                    else
                      for (final invitation in invitations)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InvitationTile(
                            invitation: invitation,
                            leagueName: league.name,
                            onRevoke: () => _revokeInvitation(invitation),
                          ),
                        ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LeagueSummary extends StatelessWidget {
  const _LeagueSummary({required this.league, required this.memberCount});

  final League league;
  final int memberCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              league.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${LeagueMessages.platform(league.platform)} · '
              '${LeagueMessages.memberCount(memberCount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _EmptyInvitationsHint extends StatelessWidget {
  const _EmptyInvitationsHint({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Noch keine offenen Einladungen. Erstelle eine Einladung und '
              'teile den Code mit deinen Mitspielern.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Einladung erstellen'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvitationDraft {
  const _InvitationDraft({required this.role, this.email});

  final MemberRole role;
  final String? email;
}

class _CreateInvitationDialog extends StatefulWidget {
  const _CreateInvitationDialog();

  @override
  State<_CreateInvitationDialog> createState() =>
      _CreateInvitationDialogState();
}

class _CreateInvitationDialogState extends State<_CreateInvitationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  var _role = MemberRole.member;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final email = _emailController.text.trim();
    Navigator.pop(
      context,
      _InvitationDraft(role: _role, email: email.isEmpty ? null : email),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Einladung erstellen'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<MemberRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Rolle'),
              items: [
                for (final role in MemberRole.values)
                  DropdownMenuItem(
                    value: role,
                    child: Text(LeagueMessages.role(role)),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _role = value ?? MemberRole.member),
            ),
            const SizedBox(height: 8),
            Text(
              LeagueMessages.roleDescription(_role),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-Mail (optional)',
                helperText: 'Nur als Notiz — der Versand läuft über Teilen.',
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                return email.isEmpty ? null : EmailValidator.validate(email);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Erstellen'),
        ),
      ],
    );
  }
}
