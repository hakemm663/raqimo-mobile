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
    return (await _chats(filter, platform: platform, search: search, max: _max)).map((List<Chat> c) {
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

/// The page above the first message shown.
enum OlderMessages { none, waiting, loading, failed }

typedef ThreadView = ({
  Chat chat,
  List<ChatMessage> messages,
  bool canAnswer,
  bool aiReady,
  OlderMessages older,

  /// Sends an order, and makes one from a cart.
  bool orders,
  bool makesOrders,
});

class ThreadCubit extends LoadCubit<ThreadView> {
  ThreadCubit(this._thread, this._read, this._setup, super._access, this.id);
  final GetChatThread _thread;
  final MarkChatRead _read;
  final GetInboxSetup _setup;
  final String id;
  bool? _aiReady;

  /// The pages above the newest one, oldest first, and where the next starts.
  List<ChatMessage> _above = const <ChatMessage>[];
  DateTime? _oldest;
  bool _hasMore = false;

  @override
  Future<Either<Failure, ThreadView>> fetch(WorkspaceAccess? access) async {
    final bool canAnswer = access?.answersChats ?? false;
    final Either<Failure, ChatThread> r = await _thread(id);
    _aiReady ??= canAnswer ? (await _setup()).toNullable()?.aiReady : false;
    // Someone who only looks must not tell the customer it was read.
    if (canAnswer && (r.toNullable()?.chat.unread ?? 0) > 0) await _read(id);
    return r.map((ChatThread t) {
      final LoadState<ThreadView> now = state;
      final List<ChatMessage> shown = now is LoadDone<ThreadView> ? now.data.messages : const <ChatMessage>[];
      if (_oldest == null) {
        _oldest = t.oldest;
        _hasMore = t.hasMore;
      } else if (t.oldest case final DateTime start) {
        // New messages push the first ones out of the newest page: keep them.
        final Set<String> page = <String>{for (final ChatMessage m in t.messages) m.id};
        _above = <ChatMessage>[
          for (final ChatMessage m in shown)
            if (m.at.isBefore(start) && !page.contains(m.id)) m,
        ];
      }
      return (
        chat: t.chat,
        messages: <ChatMessage>[..._above, ...t.messages],
        canAnswer: canAnswer,
        aiReady: _aiReady ?? false,
        orders: canAnswer && access!.can('orders'),
        makesOrders: canAnswer && access!.canWrite('orders'),
        older: now is LoadDone<ThreadView> && now.data.older == OlderMessages.loading
            ? OlderMessages.loading
            : _hasMore
                ? OlderMessages.waiting
                : OlderMessages.none,
      );
    });
  }

  /// The 200 messages above the first one shown.
  Future<void> loadOlder() async {
    final LoadState<ThreadView> s = state;
    if (s is! LoadDone<ThreadView> || !_hasMore || s.data.older == OlderMessages.loading) return;
    _show(s.data.messages, OlderMessages.loading);
    final ChatThread? page = (await _thread(id, before: _oldest)).toNullable();
    final LoadState<ThreadView> now = state;
    if (isClosed || now is! LoadDone<ThreadView>) return;
    if (page == null) return _show(now.data.messages, OlderMessages.failed);
    _hasMore = page.hasMore && page.oldest != null;
    _oldest = page.oldest ?? _oldest;
    final Set<String> have = <String>{for (final ChatMessage m in now.data.messages) m.id};
    _show(<ChatMessage>[
      for (final ChatMessage m in page.messages)
        if (!have.contains(m.id)) m,
      ...now.data.messages,
    ], _hasMore ? OlderMessages.waiting : OlderMessages.none);
  }

  /// Takes a hidden message away, also from a page that is not read again.
  void forget(String messageId) {
    if (state case LoadDone<ThreadView>(:final ThreadView data)) {
      _show(<ChatMessage>[
        for (final ChatMessage m in data.messages)
          if (m.id != messageId) m,
      ], data.older);
    }
  }

  void _show(List<ChatMessage> messages, OlderMessages older) {
    if (state case LoadDone<ThreadView>(:final ThreadView data)) {
      emit(LoadDone<ThreadView>((
        chat: data.chat,
        messages: messages,
        canAnswer: data.canAnswer,
        aiReady: data.aiReady,
        older: older,
        orders: data.orders,
        makesOrders: data.makesOrders,
      )));
    }
  }
}
