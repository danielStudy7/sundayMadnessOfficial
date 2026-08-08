import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/invitation_preview.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_validators.dart';
import 'package:sunday_madness_official/features/leagues/presentation/widgets/role_chip.dart';

/// Einladung einlösen: Token eingeben, Status prüfen, Liga beitreten.
class JoinLeaguePage extends ConsumerStatefulWidget {
  const JoinLeaguePage({this.token, super.key});

  static const String routePath = AppRoutes.joinLeague;
  static const String routeName = 'league-join';

  /// Vorbelegter Token, z. B. aus einem geteilten Link.
  final String? token;

  @override
  ConsumerState<JoinLeaguePage> createState() => _JoinLeaguePageState();
}

class _JoinLeaguePageState extends ConsumerState<JoinLeaguePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tokenController =
      TextEditingController(text: widget.token ?? '');

  InvitationPreview? _preview;
  String? _errorMessage;
  var _isLoading = false;

  @override
  void initState() {
    super.initState();
    if ((widget.token ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkToken());
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _checkToken() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _preview = null;
    });

    try {
      final preview = await ref
          .read(leaguesRepositoryProvider)
          .previewInvitation(_tokenController.text);
      if (mounted) {
        setState(() => _preview = preview);
      }
    } on LeagueFailure catch (failure) {
      _setError(LeagueMessages.forFailure(failure));
    } catch (_) {
      _setError(LeagueMessages.forFailure(const LeagueUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _join() async {
    if (_isLoading) {
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final leagueId = await ref
          .read(leaguesRepositoryProvider)
          .redeemInvitation(_tokenController.text);

      ref
        ..invalidate(myLeaguesProvider)
        ..invalidate(currentManagerIdProvider)
        ..invalidate(leagueMembersProvider(leagueId));

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Willkommen in der Liga!')),
      );
      context.go(AppRoutes.leagueDashboard(leagueId));
    } on LeagueFailure catch (failure) {
      _setError(LeagueMessages.forFailure(failure));
    } catch (_) {
      _setError(LeagueMessages.forFailure(const LeagueUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      return;
    }
    _tokenController.text = text;
    await _checkToken();
  }

  void _setError(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _errorMessage = message;
      _preview = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = _preview;

    return Scaffold(
      appBar: AppBar(title: const Text('Einladung einlösen')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Gib den Einladungscode ein, den du von einem Owner oder '
                    'Admin der Liga bekommen hast.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _tokenController,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _checkToken(),
                      decoration: InputDecoration(
                        labelText: 'Einladungscode',
                        suffixIcon: IconButton(
                          tooltip: 'Aus Zwischenablage einfügen',
                          onPressed: _isLoading ? null : _pasteFromClipboard,
                          icon: const Icon(Icons.content_paste),
                        ),
                      ),
                      validator: InvitationTokenValidator.validate,
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: _isLoading ? null : _checkToken,
                    child: _isLoading && preview == null
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Einladung prüfen'),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    _StatusCard(
                      icon: Icons.error_outline,
                      color: theme.colorScheme.error,
                      message: _errorMessage!,
                    ),
                  ],
                  if (preview != null) ...[
                    const SizedBox(height: 20),
                    _InvitationPreviewCard(preview: preview),
                    const SizedBox(height: 20),
                    if (preview.isRedeemable)
                      FilledButton(
                        onPressed: _isLoading ? null : _join,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                preview.isMember
                                    ? 'Zur Liga'
                                    : 'Liga beitreten',
                              ),
                      )
                    else
                      _StatusCard(
                        icon: Icons.info_outline,
                        color: theme.colorScheme.onSurfaceVariant,
                        message: 'Diese Einladung ist nicht mehr gültig '
                            '(${LeagueMessages.inviteStatus(preview.status)}). '
                            'Bitte lass dir eine neue schicken.',
                      ),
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

class _InvitationPreviewCard extends StatelessWidget {
  const _InvitationPreviewCard({required this.preview});

  final InvitationPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    preview.leagueName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                RoleChip(role: preview.role),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${LeagueMessages.inviteStatus(preview.status)} · '
              'gültig bis ${LeagueMessages.date(preview.expiresAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (preview.isMember) ...[
              const SizedBox(height: 12),
              Text(
                'Du bist bereits Mitglied dieser Liga.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
