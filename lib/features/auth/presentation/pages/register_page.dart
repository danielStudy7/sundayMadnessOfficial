import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_validators.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/password_text_field.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_register_consent.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_section_divider.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/social_sign_in_buttons.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  static const routeName = 'register';

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _isLoading = false;
  var _acceptedTerms = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _runAuth(Future<void> Function() action) async {
    if (_isLoading) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Konto erstellt. Bitte bestätige deine E-Mail (Link in deinem Postfach).',
          ),
        ),
      );
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthMessages.forFailure(failure))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthMessages.forFailure(const AuthUnknownFailure()))),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showTermsRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bitte bestätige zuerst die Datenschutzerklärung.'),
      ),
    );
  }

  Future<void> _submitRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await _runAuth(() async {
      await ref.read(authRepositoryProvider).registerWithEmailAndPassword(
            username: _usernameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Wer über einen Einladungslink kommt, soll nach der Anmeldung dort
    // weitergehen — das Ziel muss also auch am Anmelden-Link hängen.
    // maybeOf, weil Widget-Tests die Seite ohne Router aufbauen.
    final redirectTarget = GoRouter.maybeOf(
      context,
    )?.state.uri.queryParameters[AppRoutes.redirectParam];

    return AuthScaffold(
      title: 'Konto erstellen',
      subtitle: 'Registriere dich mit E-Mail oder einem Anbieter deiner Wahl.',
      showBackButton: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _usernameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Benutzername',
                helperText: 'Öffentlicher Anzeigename in der App',
              ),
              validator: UsernameValidator.validate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'E-Mail',
              ),
              validator: EmailValidator.validate,
            ),
            const SizedBox(height: 16),
            PasswordTextField(
              controller: _passwordController,
              label: 'Passwort',
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitRegister(),
              validator: PasswordValidator.validate,
            ),
            AuthRegisterConsent(
              value: _acceptedTerms,
              onChanged: (value) => setState(() => _acceptedTerms = value ?? false),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _isLoading || !_acceptedTerms ? null : _submitRegister,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Konto erstellen'),
            ),
            const SizedBox(height: 20),
            const AuthSectionDivider(),
            const SizedBox(height: 20),
            SocialSignInButtons(
              googleLabel: 'Mit Google registrieren',
              appleLabel: 'Mit Apple registrieren',
              isLoading: _isLoading,
              onGooglePressed: _acceptedTerms
                  ? () => _runAuth(
                        () => ref.read(authRepositoryProvider).signInWithGoogle(),
                      )
                  : _showTermsRequired,
              onApplePressed: _acceptedTerms
                  ? () => _runAuth(
                        () => ref.read(authRepositoryProvider).signInWithApple(),
                      )
                  : _showTermsRequired,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () => context.go(
                        redirectTarget == null || redirectTarget.isEmpty
                            ? AppRoutes.login
                            : AppRoutes.loginWithRedirect(redirectTarget),
                      ),
              child: const Text('Bereits ein Konto? Anmelden'),
            ),
          ],
        ),
      ),
    );
  }
}
