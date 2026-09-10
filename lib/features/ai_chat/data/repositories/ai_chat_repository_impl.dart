import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../datasources/ai_chat_remote_data_source.dart';
import '../models/chat_message_model.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final AiChatRemoteDataSource _remote;
  const AiChatRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
  }) async {
    try {
      final Map<String, dynamic> data = await _remote.ask(
        question: question,
        conversationId: conversationId,
        history: history
            .map((ChatMessage m) => <String, String>{
                  'role': m.role == ChatRole.user ? 'user' : 'assistant',
                  'content': m.content,
                })
            .toList(growable: false),
      );
      return right(AiAskResultModel.fromJson(data));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> confirm(String proposalId) async {
    try {
      await _remote.confirm(proposalId);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reject(String proposalId) async {
    try {
      await _remote.reject(proposalId);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
