// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, you can send tap and
// scroll gestures. This test verifies the initial Abot chat interface.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:abot/main.dart';
import 'package:abot/models/chat_message.dart';
import 'package:abot/pages/chat_page.dart';
import 'package:abot/widgets/chat_bubble.dart';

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

  testWidgets('assistant answer can be copied', (WidgetTester tester) async {
    String? copiedText;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall methodCall,
    ) async {
      if (methodCall.method == 'Clipboard.setData') {
        copiedText =
            (methodCall.arguments as Map<Object?, Object?>)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatBubble(
            message: ChatMessage(text: 'Jawaban chatbot', isUser: false),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Salin jawaban'));
    await tester.pumpAndSettle();

    expect(copiedText, 'Jawaban chatbot');
    expect(find.text('Jawaban disalin'), findsOneWidget);
  });

  testWidgets('user messages show copy and edit actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatBubble(
            message: ChatMessage(text: 'Pesan pengguna', isUser: true),
            onEdit: _noop,
          ),
        ),
      ),
    );

    expect(find.byTooltip('Salin pesan'), findsOneWidget);
    expect(find.byTooltip('Edit pesan'), findsOneWidget);
  });

  testWidgets('editing a user message refreshes its bot reply', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final sentMessages = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: ChatPage(
          messageSender: (text) async {
            sentMessages.add(text);
            return 'Balasan untuk $text';
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Pertanyaan lama');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Balasan untuk Pertanyaan lama'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit pesan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Pertanyaan baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(sentMessages, ['Pertanyaan lama', 'Pertanyaan baru']);
    expect(find.text('Pertanyaan lama'), findsNothing);
    expect(find.text('Balasan untuk Pertanyaan lama'), findsNothing);
    expect(find.text('Pertanyaan baru'), findsOneWidget);
    expect(find.text('Balasan untuk Pertanyaan baru'), findsOneWidget);
  });
}

void _noop() {}
