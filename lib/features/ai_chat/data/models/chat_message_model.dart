// lib/features/ai_chat/data/models/chat_message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.role,
    required super.timestamp,
    super.isStreaming,
    super.productId,
  });

  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessageModel(
      id: doc.id,
      text: data['text'] as String,
      role: (data['role'] as String) == 'user'
          ? MessageRole.user
          : MessageRole.model,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      productId: data['productId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'text': text,
        'role': role == MessageRole.user ? 'user' : 'model',
        'timestamp': Timestamp.fromDate(timestamp),
        if (productId != null) 'productId': productId,
      };

  factory ChatMessageModel.streaming(String partialText) => ChatMessageModel(
        id: '',
        text: partialText,
        role: MessageRole.model,
        timestamp: DateTime.now(),
        isStreaming: true,
      );
}
