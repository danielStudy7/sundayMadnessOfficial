import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/home/presentation/widgets/info_tile.dart';

void main() {
  testWidgets('InfoTile zeigt Label und Wert', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InfoTile(label: 'Test', value: 'Wert'),
        ),
      ),
    );

    expect(find.text('Test'), findsOneWidget);
    expect(find.text('Wert'), findsOneWidget);
  });
}
