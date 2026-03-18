import 'package:flutter_test/flutter_test.dart';

import 'package:agri_guard/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AgriGuardApp());

    // Verify that the title is there.
    expect(find.text('AgriGuard 🌿'), findsOneWidget);
  });
}
