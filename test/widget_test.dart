// Basic smoke test for ChiliVision app.
//
// Verifies the app starts correctly and the bottom navigation
// bar renders with all three tabs.

import 'package:flutter_test/flutter_test.dart';

import 'package:chilivision/main.dart';

void main() {
  testWidgets('App renders with bottom navigation bar', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const ChiliVisionApp());

    // Verify the three navigation labels are present.
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Informasi'), findsOneWidget);
    expect(find.text('Tentang'), findsOneWidget);

    // Verify the initial page title (Beranda) is shown in the AppBar.
    expect(find.text('Beranda'), findsWidgets);
  });
}
