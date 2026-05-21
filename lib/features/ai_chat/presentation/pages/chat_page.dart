// lib/features/ai_chat/presentation/pages/chat_page.dart
import 'package:artesanias_andinas_lab13/core/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String? productContext;
  final String? productName;

  const ChatPage({super.key, this.productContext, this.productName});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ✅ CORREGIDO: usar uid en lugar de id
      final user = ref.read(authProvider).valueOrNull;
      if (user != null) {
        ref.read(chatProvider.notifier).loadHistory(user.uid); // ← uid, no id
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    ref.listen<ChatState>(chatProvider, (prev, next) {
      if (next.messages.length != (prev?.messages.length ?? 0)) {
        _scrollToBottom();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () => ref.read(chatProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tupac - Asistente IA'),
            if (widget.productName != null)
              Text(
                widget.productName!,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Nueva conversación',
            onPressed: () => ref.read(chatProvider.notifier).reset(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.messages.isEmpty && !chatState.isLoading
                ? _WelcomeWidget(productName: widget.productName)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: chatState.messages.length,
                    itemBuilder: (_, i) => MessageBubble(
                      message: chatState.messages[i],
                    ),
                  ),
          ),
          ChatInputBar(
            isLoading: chatState.isLoading,
            onSend: (text) => ref.read(chatProvider.notifier).sendMessage(
                  text: text,
                  productContext: widget.productContext,
                ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeWidget extends StatelessWidget {
  final String? productName;
  const _WelcomeWidget({this.productName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            Text(
              productName != null
                  ? "Pregunta sobre $productName"
                  : "¡Hola! Soy Tupac, tu asistente de artesanías andinas",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              "Puedo ayudarte a conocer más sobre nuestras artesanías, técnicas tradicionales y cultura andina.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
