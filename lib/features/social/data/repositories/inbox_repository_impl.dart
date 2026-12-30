import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/inbox.dart';
import '../../domain/repositories/inbox_repository.dart';
import '../datasources/inbox_live_data_source.dart';
import '../datasources/inbox_remote_data_source.dart';

class InboxRepositoryImpl implements InboxRepository {
  const InboxRepositoryImpl(this._remote, this._live);
  final InboxRemoteDataSource _remote;
  final InboxLiveDataSource _live;

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _do(Future<void> Function() call) => _try(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, InboxSetup>> getSetup() => _try(_remote.getSetup);
  @override
  Future<Either<Failure, List<Chat>>> getChats(ChatFilter filter,
          {ChatPlatform? platform, String? search, required int max}) =>
      _try(() => _remote.getChats(filter, platform: platform, search: search, max: max));
  @override
  Future<Either<Failure, Map<String, String>>> getPhotos(List<String> chatIds) =>
      _try(() => _remote.getPhotos(chatIds));
  @override
  Future<Either<Failure, ChatThread>> getThread(String chatId, {DateTime? before}) =>
      _try(() => _remote.getThread(chatId, before: before));
  @override
  Future<Either<Failure, Unit>> markRead(String chatId) => _do(() => _remote.markRead(chatId));
  @override
  Future<Either<Failure, Unit>> sendText(String chatId, String text, {required String key}) =>
      _do(() => _remote.sendText(chatId, text, key: key));
  @override
  Future<Either<Failure, Unit>> sendPhoto(String chatId, ChatPhoto photo, {String? caption, required String key}) =>
      _do(() => _remote.sendPhoto(chatId, photo, caption: caption, key: key));
  @override
  Future<Either<Failure, Unit>> sendProducts(String chatId, List<String> productIds,
          {String? text, required String key}) =>
      _do(() => _remote.sendProducts(chatId, productIds, text: text, key: key));
  @override
  Future<Either<Failure, List<ChatOrder>>> getOrders(String chatId) => _try(() => _remote.getOrders(chatId));
  @override
  Future<Either<Failure, Unit>> sendOrder(String chatId, String orderId, {required String key}) =>
      _do(() => _remote.sendOrder(chatId, orderId, key: key));
  @override
  Future<Either<Failure, Unit>> sendTemplate(String chatId, ChatTemplate template, List<String> values) =>
      _do(() => _remote.sendTemplate(chatId, template, values));
  @override
  Future<Either<Failure, Unit>> sendSuggestion(String messageId, {String? text}) =>
      _do(() => _remote.sendSuggestion(messageId, text: text));
  @override
  Future<Either<Failure, Unit>> react(String messageId, String? emoji) => _do(() => _remote.react(messageId, emoji));
  @override
  Future<Either<Failure, bool>> suggest(String chatId) => _try(() => _remote.suggest(chatId));
  @override
  Future<Either<Failure, Unit>> dropSuggestion(String messageId) => _do(() => _remote.dropSuggestion(messageId));
  @override
  Future<Either<Failure, Unit>> hideMessage(String messageId) => _do(() => _remote.hideMessage(messageId));
  @override
  Future<Either<Failure, Unit>> setOpen(String chatId, {required bool open}) =>
      _do(() => _remote.update(chatId, <String, dynamic>{'status': open ? 'open' : 'closed'}));
  @override
  Future<Either<Failure, Unit>> setAiPaused(String chatId, {required bool paused}) =>
      _do(() => _remote.update(chatId, <String, dynamic>{'aiPaused': paused}));
  @override
  Future<Either<Failure, Unit>> assign(String chatId, String? userId) =>
      _do(() => _remote.update(chatId, <String, dynamic>{'assignedUserId': userId}));
  @override
  Future<Either<Failure, List<SavedReply>>> getSavedReplies() => _try(_remote.getSavedReplies);
  @override
  Future<Either<Failure, List<ChatTemplate>>> getTemplates(String chatId) => _try(() => _remote.getTemplates(chatId));
  @override
  Stream<void> watch() => _live.watch();
}
