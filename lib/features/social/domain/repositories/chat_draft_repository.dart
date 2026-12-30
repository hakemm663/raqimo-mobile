/// What somebody began to write to a customer. It stays on this phone.
abstract interface class ChatDraftRepository {
  Future<String?> read(String chatId);

  /// Null forgets it.
  Future<void> keep(String chatId, String? text);
}
