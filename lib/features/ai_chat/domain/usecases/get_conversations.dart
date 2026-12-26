import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/ai_conversation.dart';
import '../repositories/ai_chat_repository.dart';

class GetConversations {
  final AiChatRepository _repository;
  const GetConversations(this._repository);

  Future<Either<Failure, List<AiConversation>>> call() =>
      _repository.getConversations();
}
