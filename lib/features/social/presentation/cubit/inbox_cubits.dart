import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either, right;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/inbox.dart';
import '../../domain/usecases/inbox_usecases.dart';

typedef InboxView = ({List<Chat> chats, InboxSetup setup, bool hasMore});

class InboxCubit extends LoadCubit<InboxView> {
  InboxCubit(this._setup, this._chats, this._getPhotos, super._access);
  final GetInboxSetup _setup;
  final GetChats _chats;
  final GetChatPhotos _getPhotos;

  /// Photos asked for since the page opened; null while there is none.
  final Map<String, String?> _photos = <String, String?>{};

  static const int _page = 100;
  int _max = _page;
  ChatFilter filter = ChatFilter.open;
  ChatPlatform? platform;
  String search = '';
  InboxSetup? _known;

  @override
  Future<Either<Failure, InboxView>> fetch(WorkspaceAccess? access) async {
    // Asked once: the channels do not change while someone reads the chats.
    if (_known == null) {
      final Either<Failure, InboxSetup> s = await _setup();
      if (s.toNullable() case final InboxSetup setup) {
        _known = setup;
      } else {
        return s.map((InboxSetup setup) => (chats: const <Chat>[], setup: setup, hasMore: false));
      }
    }
    final InboxSetup setup = _known!;
    if (!setup.connected) {
      _known = null; // Someone may connect one on the web meanwhile.
      return right((chats: const <Chat>[], setup: setup, hasMore: false));
    }
    return (await _chats(filter, platform: platform, search: search, max: _max))
        .map((List<Chat> c) {
      unawaited(_photosFor(c));
      return (chats: _dressed(c), setup: setup, hasMore: c.length >= _max);
    });
  }

  List<Chat> _dressed(List<Chat> chats) => <Chat>[for (final Chat c in chats) c.withPhoto(_photos[c.id])];

  /// After the list, never before it: Meta can be slow, and WhatsApp has none.
  Future<void> _photosFor(List<Chat> chats) async {
    final List<String> ids = <String>[
      for (final Chat c in chats)
        if (c.platform != ChatPlatform.whatsapp && !_photos.containsKey(c.id)) c.id,
    ].take(100).toList();
    if (ids.isEmpty) return;
    for (final String id in ids) {
      _photos[id] = null;
    }
    final Map<String, String>? found = (await _getPhotos(ids)).toNullable();
    if (found == null || found.isEmpty || isClosed) return;
    _photos.addAll(found);
    if (state case LoadDone<InboxView>(:final InboxView data)) {
      emit(LoadDone<InboxView>((chats: _dressed(data.chats), setup: data.setup, hasMore: data.hasMore)));
    }
  }

  Future<void> show(ChatFilter filter) {
    this.filter = filter;
    _max = _page;
    return load();
  }

  /// One app, or null for all of them.
  Future<void> only(ChatPlatform? platform) {
    this.platform = platform;
    _max = _page;
    return load();
  }

  Future<void> find(String text) {
    search = text;
    _max = _page;
    return load(quiet: true);
  }

  Future<void> more() {
    _max += _page;
    return load(quiet: true);
  }
}

typedef ThreadView = ({Chat chat, List<ChatMessage> messages, bool canAnswer, bool aiReady});

class ThreadCubit extends LoadCubit<ThreadView> {
  ThreadCubit(this._thread, this._read, this._setup, super._access, this.id);
  final GetChatThread _thread;
  final MarkChatRead _read;
  final GetInboxSetup _setup;
  final String id;
  bool? _aiReady;

  @override
  Future<Either<Failure, ThreadView>> fetch(WorkspaceAccess? access) async {
    final bool canAnswer = access?.answersChats ?? false;
    final Either<Failure, ChatThread> r = await _thread(id);
    _aiReady ??= canAnswer ? (await _setup()).toNullable()?.aiReady : false;
    // Someone who only looks must not tell the customer it was read.
    if (canAnswer && (r.toNullable()?.chat.unread ?? 0) > 0) await _read(id);
    return r.map((ChatThread t) => (chat: t.chat, messages: t.messages, canAnswer: canAnswer, aiReady: _aiReady ?? false));
  }
}
