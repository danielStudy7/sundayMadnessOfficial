import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';

/// Codewall: ohne gültigen Einladungscode kommt niemand weiter.
class CodewallPage extends ConsumerStatefulWidget {
  const CodewallPage({super.key});

  static const routeName = 'codewall';

  @override
  ConsumerState<CodewallPage> createState() => _CodewallPageState();
}

class _CodewallPageState extends ConsumerState<CodewallPage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  bool _isChecking = false;
  double _progress = 0;
  int _failedAttempts = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isChecking || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isChecking = true;
      _error = null;
    });

    // Die Prüfung leitet den Schlüssel über 210.000 PBKDF2-Runden ab. Das
    // dauert und läuft im Web auf dem Thread der Oberfläche — der Fortschritt
    // zeigt, dass etwas passiert, statt die App hängend wirken zu lassen.
    final unlocked = await ref.read(accessGateProvider.notifier).unlock(
      _controller.text,
      onProgress: (progress) {
        if (mounted) {
          setState(() => _progress = progress);
        }
      },
    );

    if (!mounted) {
      return;
    }

    if (unlocked) {
      // Der Router leitet über sein Redirect auf das ursprüngliche Ziel
      // weiter, sobald der Zustand offen ist.
      setState(() => _isChecking = false);
      return;
    }

    // Jeder Fehlversuch kostet zusätzlich Zeit — gegen geduldiges Raten.
    _failedAttempts++;
    await Future<void>.delayed(Duration(milliseconds: 400 * _failedAttempts));

    if (!mounted) {
      return;
    }
    setState(() {
      _isChecking = false;
      _error = 'Dieser Code passt nicht.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Sunday Madness',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Diese App ist privat. Gib den Einladungscode ein, den '
                      'du bekommen hast.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _controller,
                      enabled: !_isChecking,
                      autofocus: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.go,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        letterSpacing: 1.2,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Einladungscode',
                        hintText: 'XXXXXXXX-XXXXXXXX-XXXXXXXX-XXXXXXXX',
                        errorText: _error,
                        prefixIcon: const Icon(Icons.key_outlined),
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Bitte gib den Einladungscode ein.'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _isChecking ? null : _submit,
                      child: _isChecking
                          ? SizedBox.square(
                              dimension: 20,
                              // Bestimmter Fortschritt: die Prüfung braucht
                              // ein paar Sekunden, ein endlos kreisender
                              // Ring würde wie ein Hänger aussehen.
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: _progress,
                              ),
                            )
                          : const Text('Zugang freischalten'),
                    ),
                    if (_isChecking) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Code wird geprüft … ${(_progress * 100).round()} %',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.privacy),
                      child: const Text('Datenschutzerklärung'),
                    ),
                    const AppCreditsFooter(),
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
