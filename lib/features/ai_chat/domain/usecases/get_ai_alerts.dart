import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_alert.dart';
import '../repositories/ai_chat_repository.dart';

/// Fetches the proactive CFO alerts shown as "AI notes" on the Home screen.
class GetAiAlerts implements UseCase<List<AiAlert>, NoParams> {
  const GetAiAlerts(this._repository);
  final AiChatRepository _repository;

  @override
  Future<Either<Failure, List<AiAlert>>> call(NoParams params) =>
      _repository.getAlerts();
}
