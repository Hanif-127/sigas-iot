import 'package:flutter_test/flutter_test.dart';
import 'package:sigas_mobile/main.dart';

void main() {
  testWidgets('SIGAS Mobile smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SigasApp());
    await tester.pumpAndSettle();

    // Verify that the app title SIGAS Mobile is displayed.
    expect(find.text('SIGAS Mobile'), findsOneWidget);
    expect(find.text('KONSENTRASI GAS LPG'), findsOneWidget);
  });
}
