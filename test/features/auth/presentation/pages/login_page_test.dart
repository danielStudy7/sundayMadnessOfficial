import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/auth/presentation/pages/login_page.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/password_text_field.dart';

void main() {
  testWidgets('LoginPage validates empty password', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginPage()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'user@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Anmelden'));
    await tester.pumpAndSettle();

    expect(find.text('Passwort ist erforderlich.'), findsOneWidget);
  });

  testWidgets('PasswordTextField toggles visibility', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PasswordTextField(
            controller: controller,
            label: 'Passwort',
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}
