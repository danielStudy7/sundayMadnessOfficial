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
import 'package:sunday_madness_official/features/auth/presentation/widgets/auth_section_divider.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/social_sign_in_buttons.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  static const routeName = 'login';

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _isLoading = false;

  @override
  void dispose() {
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
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AuthMessages.forFailure(failure))));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthMessages.forFailure(const AuthUnknownFailure())),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _submitEmailLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await _runAuth(() async {
      final repository = ref.read(authRepositoryProvider);
      await repository.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Wer über einen Einladungslink kommt, soll nach der Registrierung dort
    // weitergehen — das Ziel muss also auch am Registrieren-Link hängen.
    // maybeOf, weil Widget-Tests die Seite ohne Router aufbauen.
    final redirectTarget = GoRouter.maybeOf(
      context,
    )?.state.uri.queryParameters[AppRoutes.redirectParam];

    return AuthScaffold(
      title: 'Anmelden',
      subtitle: 'Melde dich an, um Sunday Madness zu nutzen.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'E-Mail'),
              validator: EmailValidator.validate,
            ),
            const SizedBox(height: 16),
            PasswordTextField(
              controller: _passwordController,
              label: 'Passwort',
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitEmailLogin(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Passwort ist erforderlich.';
                }
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isLoading
                    ? null
                    : () => context.push(AppRoutes.forgotPassword),
                child: const Text('Passwort vergessen?'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _isLoading ? null : _submitEmailLogin,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Anmelden'),
            ),
            const SizedBox(height: 20),
            const AuthSectionDivider(),
            const SizedBox(height: 20),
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
              onPressed: _isLoading
                  ? null
                  : () => context.push(
                      AppRoutes.registerWithRedirect(redirectTarget),
                    ),
              child: const Text('Noch kein Konto? Registrieren'),
            ),
          ],
        ),
      ),
    );
  }
}
