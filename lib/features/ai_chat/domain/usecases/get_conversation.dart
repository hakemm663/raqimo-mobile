import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/ai_conversation_detail.dart';
import '../repositories/ai_chat_repository.dart';

class GetConversation {
  final AiChatRepository _repo;
  const GetConversation(this._repo);

  Future<Either<Failure, AiConversationDetail>> call(String id) =>
      _repo.getConversation(id);
}
