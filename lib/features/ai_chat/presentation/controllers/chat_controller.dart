// lib/features/ai_chat/presentation/controllers/chat_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart'; // ← IMPORTANTE: agregar este import
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';

class ChatState {
  final List<ChatMessageEntity> messages;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isLoading,
    String? error,
  }) =>
      ChatState(
        messages: messages ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class ChatNotifier extends StateNotifier<ChatState> {
  final SendMessageStreamingUseCase _sendStreaming;
  final GetChatHistoryUseCase _getHistory;
  final _uuid = const Uuid();

  ChatNotifier(this._sendStreaming, this._getHistory)
      : super(const ChatState());

  Future<void> loadHistory(String userId) async {
    state = state.copyWith(isLoading: true);
    final result = await _getHistory(userId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (msgs) => state = state.copyWith(messages: msgs, isLoading: false),
    );
  }

  Future<void> sendMessage({
    required String text,
    String? productContext,
  }) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessageEntity(
      id: _uuid.v4(),
      text: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
      productId: productContext,
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    final modelMsgId = _uuid.v4();
    final streamingMsg = ChatMessageEntity(
      id: modelMsgId,
      text: '',
      role: MessageRole.model,
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(
      messages: [...state.messages, streamingMsg],
    );

    final params = SendMessageParams(
      message: text.trim(),
      productContext: productContext,
    );

    String accumulated = '';
    await for (final chunk in _sendStreaming(params)) {
      chunk.fold(
        (f) {
          final updatedMsgs = state.messages
              .map((m) => m.id == modelMsgId
                  ? m.copyWith(text: "Error: ${f.message}", isStreaming: false)
                  : m)
              .toList();
          state = state.copyWith(messages: updatedMsgs, isLoading: false);
        },
        (token) {
          accumulated += token;
          final updatedMsgs = state.messages
              .map(
                  (m) => m.id == modelMsgId ? m.copyWith(text: accumulated) : m)
              .toList();
          state = state.copyWith(messages: updatedMsgs);
        },
      );
    }

    final finalMsgs = state.messages
        .map((m) => m.id == modelMsgId ? m.copyWith(isStreaming: false) : m)
        .toList();
    state = state.copyWith(messages: finalMsgs, isLoading: false);
  }

  void clearError() => state = state.copyWith(error: null);

  void reset() {
    state = const ChatState();
    sl<AiChatRepository>().resetSession();
  }
}

final chatProvider = StateNotifierProvider.autoDispose<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(
    sl<SendMessageStreamingUseCase>(),
    sl<GetChatHistoryUseCase>(),
  ),
);
