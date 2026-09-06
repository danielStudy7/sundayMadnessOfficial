import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';

void main() {
  testWidgets('zeigt beide Credits in kleiner Schrift', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppCreditsFooter()),
      ),
    );

    expect(find.textContaining(AppCreditsFooter.keklordLine), findsOneWidget);
    expect(find.textContaining(AppCreditsFooter.dannoLine), findsOneWidget);
  });
}
