import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/inbox.dart';
import '../repositories/inbox_repository.dart';

class GetInboxSetup {
  const GetInboxSetup(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, InboxSetup>> call() => _repo.getSetup();
}

class GetChats {
  const GetChats(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, List<Chat>>> call(ChatFilter filter,
          {ChatPlatform? platform, String? search, int max = 100}) =>
      _repo.getChats(filter, platform: platform, search: search, max: max);
}

class GetChatPhotos {
  const GetChatPhotos(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, Map<String, String>>> call(List<String> chatIds) => _repo.getPhotos(chatIds);
}

class GetChatThread {
  const GetChatThread(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, ChatThread>> call(String chatId, {DateTime? before}) =>
      _repo.getThread(chatId, before: before);
}

class MarkChatRead {
  const MarkChatRead(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, Unit>> call(String chatId) => _repo.markRead(chatId);
}

/// Everything that reaches the customer.
class SendToCustomer {
  const SendToCustomer(this._repo);
  final InboxRepository _repo;

  static const int maxPhotoBytes = 8 * 1024 * 1024;

  Future<Either<Failure, Unit>> text(String chatId, String text, {required String key}) =>
      _repo.sendText(chatId, text.trim(), key: key);
  Future<Either<Failure, Unit>> photo(String chatId, ChatPhoto photo, {String? caption, required String key}) =>
      _repo.sendPhoto(chatId, photo, caption: caption, key: key);
  Future<Either<Failure, Unit>> template(String chatId, ChatTemplate template, List<String> values) =>
      _repo.sendTemplate(chatId, template, <String>[for (final String v in values) v.trim()]);
  Future<Either<Failure, Unit>> suggestion(String messageId, {String? text}) =>
      _repo.sendSuggestion(messageId, text: text);
  Future<Either<Failure, Unit>> reaction(String messageId, String? emoji) => _repo.react(messageId, emoji);
}

class SuggestReply {
  const SuggestReply(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, bool>> call(String chatId) => _repo.suggest(chatId);
}

class HideChatMessage {
  const HideChatMessage(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, Unit>> call(String messageId) => _repo.hideMessage(messageId);
  Future<Either<Failure, Unit>> suggestion(String messageId) => _repo.dropSuggestion(messageId);
}

class ManageChat {
  const ManageChat(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, Unit>> setOpen(String chatId, {required bool open}) => _repo.setOpen(chatId, open: open);
  Future<Either<Failure, Unit>> pauseAi(String chatId, {required bool paused}) =>
      _repo.setAiPaused(chatId, paused: paused);
  Future<Either<Failure, Unit>> assign(String chatId, String? userId) => _repo.assign(chatId, userId);
}

class GetSavedReplies {
  const GetSavedReplies(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, List<SavedReply>>> call() => _repo.getSavedReplies();
}

class GetChatTemplates {
  const GetChatTemplates(this._repo);
  final InboxRepository _repo;
  Future<Either<Failure, List<ChatTemplate>>> call(String chatId) => _repo.getTemplates(chatId);
}

class WatchInbox {
  const WatchInbox(this._repo);
  final InboxRepository _repo;
  Stream<void> call() => _repo.watch();
}
