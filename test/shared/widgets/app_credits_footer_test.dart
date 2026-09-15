import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sunday_madness_official/shared/widgets/app_credits_footer.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Sunday Madness',
      packageName: 'sunday_madness_official',
      version: '0.1.1',
      buildNumber: '2',
      buildSignature: '',
    );
  });

  testWidgets('zeigt Credits und Versionsnummer', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppCreditsFooter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(AppCreditsFooter.keklordLine), findsOneWidget);
    expect(find.textContaining(AppCreditsFooter.dannoLine), findsOneWidget);
    expect(find.textContaining('v0.1.1'), findsOneWidget);
  });
}
