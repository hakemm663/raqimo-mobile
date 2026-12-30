import '../../../../core/cache/snapshot_store.dart';
import '../../domain/repositories/chat_draft_repository.dart';

/// Belongs to one person and one business, and is deleted on sign-out, like
/// every saved copy.
class ChatDraftRepositoryImpl implements ChatDraftRepository {
  const ChatDraftRepositoryImpl(this._store);
  final SnapshotStore _store;

  static String _key(String chatId) => 'chat_draft_$chatId';

  @override
  Future<String?> read(String chatId) async => switch (await _store.read(_key(chatId))) {
        final String text => text,
        _ => null,
      };

  @override
  Future<void> keep(String chatId, String? text) async {
    if (text == null && await _store.read(_key(chatId)) == null) return;
    await _store.write(_key(chatId), text);
  }
}
