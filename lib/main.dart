import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_project/llm_service.dart';
import 'package:flutter_project/model_download_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

final messagesProvider = StateProvider<List<types.Message>>((ref) => []);
final llmServiceProvider = Provider((ref) => LlmService());

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LlmService().initialize();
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

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  @override
  void initState() {
    super.initState();
    ref.read(llmServiceProvider).isModelLoaded.addListener(() {
      setState(() {});
    });
  }

  void _handleSendPressed(types.PartialText message) {
    final llmService = ref.read(llmServiceProvider);
    if (!llmService.isModelLoaded.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please download a model first.')),
      );
      return;
    }

    final textMessage = types.TextMessage(
      author: const types.User(id: 'user'),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: message.text,
    );

    ref.read(messagesProvider.notifier).state = [
      textMessage,
      ...ref.read(messagesProvider),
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
        canLaunchUrl(url).then((canLaunch) {
          if (canLaunch) {
            launchUrl(url);
          }
        });
        break;
      default:
        final responseStream = llmService.generateResponse(message.text);
        final responseMessage = types.TextMessage(
          author: const types.User(id: 'system'),
          createdAt: DateTime.now().millisecondsSinceEpoch,
          id: const Uuid().v4(),
          text: '',
        );
        ref.read(messagesProvider.notifier).state = [
          responseMessage,
          ...ref.read(messagesProvider),
        ];
        responseStream.listen((text) {
          final messages = ref.read(messagesProvider);
          final index = messages.indexWhere((m) => m.id == responseMessage.id);
          if (index != -1) {
            final updatedMessage = (messages[index] as types.TextMessage).copyWith(
              text: (messages[index] as types.TextMessage).text + text,
            );
            final newMessages = [...messages];
            newMessages[index] = updatedMessage;
            ref.read(messagesProvider.notifier).state = newMessages;
          }
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider);
    final user = const types.User(id: 'user');
    final isModelLoaded = ref.watch(llmServiceProvider).isModelLoaded.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Chat'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.download,
              color: isModelLoaded ? Colors.green : Colors.red,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ModelDownloadScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Chat(
        messages: messages,
        onSendPressed: _handleSendPressed,
        user: user,
      ),
    );
  }
}
