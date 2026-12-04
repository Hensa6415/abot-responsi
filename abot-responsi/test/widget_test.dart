// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, you can send tap and
// scroll gestures. This test verifies the initial Abot chat interface.

import 'package:flutter_test/flutter_test.dart';

import 'package:abot/main.dart';

void main() {
  testWidgets('Abot chat renders welcome message', (WidgetTester tester) async {
    await tester.pumpWidget(const AbotApp());

    expect(find.text('Abot'), findsOneWidget);
    expect(
      find.text('Halo! Aku Abot. Ada yang bisa aku bantu?'),
      findsOneWidget,
    );
    expect(find.text('Ketik pesan...'), findsOneWidget);
  });
}
