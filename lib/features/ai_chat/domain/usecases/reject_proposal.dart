import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ai_chat_repository.dart';

class RejectProposal implements UseCase<Unit, String> {
  final AiChatRepository _repository;
  const RejectProposal(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String proposalId) =>
      _repository.reject(proposalId);
}
