import "package:flutter_test/flutter_test.dart";
import "package:mobembo_mobile/main.dart";

void main() {
  testWidgets("renders auth buttons", (tester) async {
    await tester.pumpWidget(const MobemboApp());
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text("Login"), findsOneWidget);
    expect(find.text("S'inscrire"), findsOneWidget);
  });
}
