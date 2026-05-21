// lib/features/ai_chat/domain/usecases/send_message_usecase.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/chat_message_entity.dart';
import '../repositories/ai_chat_repository.dart';

class SendMessageParams {
  final String message;
  final String? productContext;
  const SendMessageParams({required this.message, this.productContext});
}

class SendMessageUseCase {
  final AiChatRepository repository;
  SendMessageUseCase(this.repository);

  Future<Either<Failure, ChatMessageEntity>> call(
      SendMessageParams params) async {
    return await repository.sendMessage(
      message: params.message,
      productContext: params.productContext,
    );
  }
}

class SendMessageStreamingUseCase {
  final AiChatRepository repository;
  SendMessageStreamingUseCase(this.repository);

  Stream<Either<Failure, String>> call(SendMessageParams params) {
    return repository.sendMessageStreaming(
      message: params.message,
      productContext: params.productContext,
    );
  }
}
