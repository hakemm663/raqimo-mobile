import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/inbox.dart';

abstract interface class InboxRepository {
  Future<Either<Failure, InboxSetup>> getSetup();
  Future<Either<Failure, List<Chat>>> getChats(ChatFilter filter,
      {ChatPlatform? platform, String? search, required int max});

  /// Asks Meta for the profile photos again: their links run out.
  Future<Either<Failure, Map<String, String>>> getPhotos(List<String> chatIds);
  Future<Either<Failure, ChatThread>> getThread(String chatId, {DateTime? before});

  /// Clears the count; on WhatsApp the customer sees that it was read.
  Future<Either<Failure, Unit>> markRead(String chatId);

  /// These reach the customer. Only ever called from a button the person taps.
  /// The same [key] twice reaches them once.
  Future<Either<Failure, Unit>> sendText(String chatId, String text, {required String key});
  Future<Either<Failure, Unit>> sendPhoto(String chatId, ChatPhoto photo, {String? caption, required String key});
  Future<Either<Failure, Unit>> sendProducts(String chatId, List<String> productIds,
      {String? text, required String key});
  Future<Either<Failure, Unit>> sendOrder(String chatId, String orderId, {required String key});
  Future<Either<Failure, Unit>> sendTemplate(String chatId, ChatTemplate template, List<String> values);
  Future<Either<Failure, Unit>> sendSuggestion(String messageId, {String? text});
  Future<Either<Failure, Unit>> react(String messageId, String? emoji);

  /// Asks the AI for a reply; it arrives in the thread as a suggestion. True
  /// when it thinks a person should answer.
  Future<Either<Failure, bool>> suggest(String chatId);
  Future<Either<Failure, Unit>> dropSuggestion(String messageId);

  /// Hides it in Raqimo; the customer keeps it.
  Future<Either<Failure, Unit>> hideMessage(String messageId);
  Future<Either<Failure, Unit>> setOpen(String chatId, {required bool open});
  Future<Either<Failure, Unit>> setAiPaused(String chatId, {required bool paused});
  Future<Either<Failure, Unit>> assign(String chatId, String? userId);

  /// This customer's latest orders.
  Future<Either<Failure, List<ChatOrder>>> getOrders(String chatId);
  Future<Either<Failure, List<SavedReply>>> getSavedReplies();
  Future<Either<Failure, List<ChatTemplate>>> getTemplates(String chatId);

  /// A signal whenever a chat or message of this business changes.
  Stream<void> watch();
}
