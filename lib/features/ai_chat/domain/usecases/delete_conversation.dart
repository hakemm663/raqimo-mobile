import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../repositories/ai_chat_repository.dart';

class DeleteConversation {
  final AiChatRepository _repository;
  const DeleteConversation(this._repository);

  Future<Either<Failure, Unit>> call(String id) =>
      _repository.deleteConversation(id);
}
