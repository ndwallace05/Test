import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/main.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Chat page UI test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Verify that the ChatPage is rendered.
    expect(find.byType(ChatPage), findsOneWidget);

    // Verify that the app bar title is correct.
    expect(find.text('Flutter Chat'), findsOneWidget);

    // Verify that there are no messages initially.
    expect(find.byType(Chat), findsOneWidget);
    final chat = tester.widget<Chat>(find.byType(Chat));
    expect(chat.messages.isEmpty, isTrue);
  });

  testWidgets('Model download screen test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Tap the download icon.
    await tester.tap(find.byIcon(Icons.download));
    await tester.pumpAndSettle();

    // Verify that the ModelDownloadScreen is rendered.
    expect(find.text('Download Model'), findsOneWidget);
  });
}
