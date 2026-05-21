// lib/features/ai_chat/domain/usecases/get_chat_history_usecase.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/chat_message_entity.dart';
import '../repositories/ai_chat_repository.dart';

class GetChatHistoryUseCase {
  final AiChatRepository repository;
  GetChatHistoryUseCase(this.repository);

  Future<Either<Failure, List<ChatMessageEntity>>> call(String userId) async {
    return await repository.getChatHistory(userId);
  }
}
