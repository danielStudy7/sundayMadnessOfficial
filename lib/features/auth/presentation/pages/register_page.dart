import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/app/router/app_routes.dart';
import 'package:sunday_madness_official/features/auth/domain/failures/auth_failure.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_messages.dart';
import 'package:sunday_madness_official/features/auth/presentation/utils/auth_validators.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/password_text_field.dart';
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
    return AuthScaffold(
      title: 'Registrieren',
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
                border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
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
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isLoading ? null : _submitRegister,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Konto erstellen'),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            SocialSignInButtons(
              isLoading: _isLoading,
              onGooglePressed: () => _runAuth(
                () => ref.read(authRepositoryProvider).signInWithGoogle(),
              ),
              onApplePressed: () => _runAuth(
                () => ref.read(authRepositoryProvider).signInWithApple(),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _isLoading ? null : () => context.go(AppRoutes.login),
              child: const Text('Bereits ein Konto? Anmelden'),
            ),
          ],
        ),
      ),
    );
  }
}
