import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ai_conversation.dart';
import '../../domain/entities/ai_conversation_detail.dart';
import '../../domain/usecases/delete_conversation.dart';
import '../../domain/usecases/get_conversation.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/rename_conversation.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final GetConversations _getConversations;
  final GetConversation _getConversation;
  final RenameConversation _renameConversation;
  final DeleteConversation _deleteConversation;

  HistoryCubit(
    this._getConversations,
    this._getConversation,
    this._renameConversation,
    this._deleteConversation,
  ) : super(const HistoryLoading());

  Future<void> load() async {
    emit(const HistoryLoading());
    final result = await _getConversations();
    if (isClosed) return;
    result.fold(
      (f) => emit(HistoryError(f)),
      (list) => emit(HistoryLoaded(list)),
    );
  }

  /// Load a past conversation and return its detail, or null on failure.
  Future<AiConversationDetail?> openConversation(String id) async {
    final result = await _getConversation(id);
    return result.fold((_) => null, (detail) => detail);
  }

  void search(String query) {
    final HistoryState cur = state;
    if (cur is HistoryLoaded) emit(cur.copyWith(query: query));
  }

  Future<void> rename(String id, String title) async {
    final result = await _renameConversation(id, title);
    if (result.isLeft() || isClosed) return;
    final HistoryState cur = state;
    if (cur is HistoryLoaded) {
      final List<AiConversation> updated = cur.conversations
          .map((AiConversation c) =>
              c.id == id
                  ? AiConversation(
                      id: c.id,
                      title: title,
                      createdAt: c.createdAt,
                      updatedAt: DateTime.now(),
                    )
                  : c)
          .toList(growable: false);
      emit(cur.copyWith(conversations: updated));
    }
  }

  Future<bool> delete(String id) async {
    final result = await _deleteConversation(id);
    if (result.isLeft()) return false;
    if (isClosed) return true;
    final HistoryState cur = state;
    if (cur is HistoryLoaded) {
      emit(cur.copyWith(
        conversations:
            cur.conversations.where((AiConversation c) => c.id != id).toList(),
      ));
    }
    return true;
  }
}
