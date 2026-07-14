import "package:flutter_test/flutter_test.dart";
import "package:sunday_madness_official/app.dart";

void main() {
  testWidgets("App startet mit Startseite", (tester) async {
    await tester.pumpWidget(const SundayMadnessApp());
    await tester.pumpAndSettle();

    expect(find.textContaining("Willkommen bei"), findsOneWidget);
    expect(find.text("Umgebung"), findsOneWidget);
  });
}
