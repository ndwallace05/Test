import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

final messagesProvider = StateProvider<List<types.Message>>((ref) => []);

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Chat',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends ConsumerWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(messagesProvider);
    final user = const types.User(id: 'user');

    void _handleSendPressed(types.PartialText message) async {
      final textMessage = types.TextMessage(
        author: user,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: const Uuid().v4(),
        text: message.text,
      );

      ref.read(messagesProvider.notifier).state = [
        textMessage,
        ...messages,
      ];

      final command = message.text.split(' ').first;
      switch (command) {
        case '/search':
          final query = message.text.replaceFirst('/search', '').trim();
          final searchMessage = types.TextMessage(
            author: const types.User(id: 'system'),
            createdAt: DateTime.now().millisecondsSinceEpoch,
            id: const Uuid().v4(),
            text: 'Searching for: $query',
          );
          ref.read(messagesProvider.notifier).state = [
            searchMessage,
            ...ref.read(messagesProvider),
          ];
          final url = Uri.parse('https://www.google.com/search?q=$query');
          if (await canLaunchUrl(url)) {
            await launchUrl(url);
          }
          break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Chat'),
      ),
      body: Chat(
        messages: messages,
        onSendPressed: _handleSendPressed,
        user: user,
      ),
    );
  }
}
