import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ai_chat_repository.dart';

class ConfirmProposal implements UseCase<Unit, String> {
  final AiChatRepository _repository;
  const ConfirmProposal(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String proposalId) =>
      _repository.confirm(proposalId);
}
