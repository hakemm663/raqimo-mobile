import '../repositories/chat_draft_repository.dart';

class ChatDrafts {
  const ChatDrafts(this._repo);
  final ChatDraftRepository _repo;

  Future<String?> read(String chatId) => _repo.read(chatId);

  Future<void> keep(String chatId, String text) => _repo.keep(chatId, text.trim().isEmpty ? null : text);
}
