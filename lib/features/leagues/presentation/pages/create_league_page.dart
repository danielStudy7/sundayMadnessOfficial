import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';
import 'package:sunday_madness_official/features/leagues/domain/failures/league_failure.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/utils/league_validators.dart';

/// Legt Liga, eigenen Manager und die owner-Mitgliedschaft an.
class CreateLeaguePage extends ConsumerStatefulWidget {
  const CreateLeaguePage({super.key});

  static const String routePath = AppRoutes.createLeague;
  static const String routeName = 'league-create';

  @override
  ConsumerState<CreateLeaguePage> createState() => _CreateLeaguePageState();
}

class _CreateLeaguePageState extends ConsumerState<CreateLeaguePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _externalIdController = TextEditingController();
  var _platform = LeaguePlatform.nflFantasy;
  var _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _externalIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final leagueId = await ref.read(leaguesRepositoryProvider).createLeague(
            name: _nameController.text,
            platform: _platform,
            externalId: _externalIdController.text,
          );

      ref
        ..invalidate(myLeaguesProvider)
        ..invalidate(currentManagerIdProvider);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Liga erstellt. Du bist Owner — lade jetzt Mitspieler ein.'),
        ),
      );
      context.go(AppRoutes.leagueMembers(leagueId));
    } on LeagueFailure catch (failure) {
      _showError(LeagueMessages.forFailure(failure));
    } catch (_) {
      _showError(LeagueMessages.forFailure(const LeagueUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Liga erstellen')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Du wirst automatisch Owner der neuen Liga und kannst '
                      'anschließend Mitspieler einladen.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Liga-Name',
                        hintText: 'z. B. Sunday Madness',
                      ),
                      validator: LeagueNameValidator.validate,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<LeaguePlatform>(
                      initialValue: _platform,
                      decoration: const InputDecoration(labelText: 'Plattform'),
                      items: [
                        for (final platform in LeaguePlatform.values)
                          DropdownMenuItem(
                            value: platform,
                            child: Text(LeagueMessages.platform(platform)),
                          ),
                      ],
                      onChanged: _isLoading
                          ? null
                          : (value) => setState(
                                () => _platform = value ?? LeaguePlatform.other,
                              ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _externalIdController,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'ID auf der Plattform (optional)',
                        helperText: 'Für den späteren Import, z. B. die Sleeper league_id.',
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Liga erstellen'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
