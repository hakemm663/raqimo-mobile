import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../repositories/ai_chat_repository.dart';

class RenameConversation {
  final AiChatRepository _repository;
  const RenameConversation(this._repository);

  Future<Either<Failure, Unit>> call(String id, String title) =>
      _repository.renameConversation(id, title);
}
