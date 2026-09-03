import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_validators.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_scaffold.dart';

/// Ziel des Links aus der „Passwort zurücksetzen“-Mail.
///
/// Das Supabase-SDK löst den Recovery-Token beim Laden der Seite ein, der
/// Nutzer ist hier also bereits angemeldet — er muss nur noch ein neues
/// Passwort setzen. Ohne gültigen Link fehlt die Session; dann wird statt des
/// Formulars der Weg zurück zur Anforderung angeboten.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  static const routeName = 'reset-password';

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _isLoading = false;
  var _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(newPassword: _passwordController.text);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwort geändert. Du bist angemeldet.')),
      );
      context.go(AppRoutes.leagues);
    } on AuthFailure catch (failure) {
      _showError(AuthMessages.forFailure(failure));
    } catch (_) {
      _showError(AuthMessages.forFailure(const AuthUnknownFailure()));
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final hasRecoverySession =
        ref.watch(authRepositoryProvider).currentUser != null;

    return AuthScaffold(
      title: 'Neues Passwort',
      showLegalFooter: false,
      child: hasRecoverySession
          ? _buildForm(context)
          : _buildExpiredHint(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Wähle ein neues Passwort. Danach bist du direkt angemeldet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: 'Neues Passwort',
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                tooltip: _obscure ? 'Passwort anzeigen' : 'Passwort verbergen',
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: PasswordValidator.validate,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmController,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.newPassword],
            decoration: const InputDecoration(
              labelText: 'Passwort wiederholen',
            ),
            validator: (value) => value == _passwordController.text
                ? null
                : 'Die Passwörter stimmen nicht überein.',
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Passwort speichern'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiredHint(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Dieser Link ist abgelaufen oder wurde schon benutzt. '
          'Fordere einen neuen Link an.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => context.go(AppRoutes.forgotPassword),
          child: const Text('Neuen Link anfordern'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Zurück zur Anmeldung'),
        ),
      ],
    );
  }
}
