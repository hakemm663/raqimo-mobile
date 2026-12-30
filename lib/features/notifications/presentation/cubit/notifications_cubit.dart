import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/push/notification_route.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/live_notification.dart';
import '../../domain/usecases/notifications_usecases.dart';

sealed class NotificationsState {
  const NotificationsState();
  int get unread => 0;
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded(this.items);
  final List<AppNotification> items;
  @override
  int get unread => items.where((AppNotification n) => !n.isRead).length;
}

class NotificationsError extends NotificationsState {
  const NotificationsError(this.message, {this.previous = const <AppNotification>[]});
  final String message;
  final List<AppNotification> previous;
}

/// App-wide inbox (one instance): the bell badge and the inbox page read the
/// same state. Foreground pushes trigger a refresh.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._get,
    this._markRead,
    this._markAllRead,
    this._register,
    this._unregister,
    this._watch,
    this._watchLive,
    this._setLive,
    this._getAccess,
    this._requestPermission,
  ) : super(const NotificationsInitial());

  final GetNotifications _get;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;
  final RegisterPushDevice _register;
  final UnregisterPushDevice _unregister;
  final WatchPushes _watch;
  final WatchLiveNotifications _watchLive;
  final SetLiveNotifications _setLive;
  final GetWorkspaceAccess _getAccess;
  final RequestPushPermission _requestPermission;
  StreamSubscription<void>? _sub;
  StreamSubscription<LiveNotification>? _liveSub;
  Timer? _poll;

  /// How often to re-fetch the inbox while the app is foregrounded. Keeps the
  /// bell badge "live" even when a push is delayed or FCM is unavailable — a
  /// new payment/view shows up within this window without any user action.
  static const Duration _pollInterval = Duration(seconds: 45);

  /// Call once signed in with a business: loads the inbox, opens the Realtime
  /// socket, registers for push, caches the role for notification routing, and
  /// starts the foreground poll (a fallback for when Realtime is not
  /// connected). Idempotent — safe to call again on a business switch.
  Future<void> start() async {
    _sub ??= _watch().listen((_) => load());
    _liveSub ??= _watchLive().listen(_onLive);
    await load();
    await _setLive(true);
    await _register(const NoParams());
    unawaited(_loadRole());
    _startPolling();
  }

  /// Caches whether the user is a manager so a notification tap lands an
  /// employee on their own page (e.g. a courier on /my-deliveries).
  Future<void> _loadRole() async {
    final result = await _getAccess(const NoParams());
    if (isClosed) return;
    result.fold((_) {}, (access) => setCurrentUserIsManager(access.isManager));
  }

  /// A live notification arrived (Supabase Realtime). Merge it into the loaded
  /// inbox with no round trip; dedupe against a row we already have (the same
  /// event can also come through a foreground push refresh).
  void _onLive(LiveNotification n) {
    final NotificationsState s = state;
    if (s is NotificationsLoaded) {
      if (s.items.any((AppNotification x) => x.id == n.id)) return;
      emit(NotificationsLoaded(<AppNotification>[n.toAppNotification(), ...s.items]));
    } else {
      load();
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(_pollInterval, (_) => load());
  }

  /// App moved to the background/inactive — close the Realtime socket and stop
  /// polling (saves battery and data). Pushes still wake the app;
  /// [resumeLiveUpdates] re-opens the socket and restarts the poll.
  void pauseLiveUpdates() {
    _poll?.cancel();
    _setLive(false);
  }

  /// App returned to the foreground — re-open the socket, fetch once
  /// immediately so the badge is current, then resume the periodic poll.
  /// No-op until [start] has run.
  Future<void> resumeLiveUpdates() async {
    if (_sub == null) return; // not signed in / not started yet
    // The phone may have cut a socket that was left open: always a fresh one.
    await _setLive(false);
    if (isClosed || _sub == null) return;
    unawaited(_setLive(true));
    // Android: re-register the FCM token on every return to foreground (it can
    // rotate while the app is backgrounded). Safe no-op where push is absent.
    unawaited(_register(const NoParams()));
    unawaited(load());
    _startPolling();
  }

  /// The one explicit permission ask, from the after-sign-in sheet. Returns
  /// whether permission is now granted.
  Future<bool> requestPermission() async {
    final result = await _requestPermission(const NoParams());
    return result.getOrElse((_) => false);
  }

  /// Before signing out: stop pushes to this device (needs the session).
  Future<void> unregisterDevice() async => _unregister(const NoParams());

  /// After sign-out: forget the previous account's inbox and close the socket.
  Future<void> reset() async {
    _poll?.cancel();
    _poll = null;
    await _sub?.cancel();
    _sub = null;
    await _liveSub?.cancel();
    _liveSub = null;
    await _setLive(false);
    // A session can also end without the sign-out button, or without a line.
    unawaited(_unregister(const NoParams()));
    emit(const NotificationsInitial());
  }

  /// Re-fetches the inbox and unread count without emitting a loading state.
  /// Safe to call from PushService foreground handler or app-lifecycle resume.
  Future<void> refresh() => load();

  Future<void> load() async {
    final result = await _get(const NoParams());
    if (isClosed) return;
    result.fold(
      (f) => emit(NotificationsError(
        mapFailureToMessage(f, fallback: 'Notifications could not be loaded.'),
        previous: state is NotificationsLoaded ? (state as NotificationsLoaded).items : const <AppNotification>[],
      )),
      (items) => emit(NotificationsLoaded(items)),
    );
  }

  /// Fetches the inbox and answers with the unread rows it did not have yet.
  /// Nothing before the first load: old news is no news.
  Future<List<AppNotification>> loadNew() async {
    final NotificationsState before = state;
    await load();
    final NotificationsState now = state;
    if (before is! NotificationsLoaded || now is! NotificationsLoaded) return const <AppNotification>[];
    final Set<String> had = <String>{for (final AppNotification n in before.items) n.id};
    return <AppNotification>[
      for (final AppNotification n in now.items)
        if (!n.isRead && !had.contains(n.id)) n,
    ];
  }

  Future<void> markRead(String id) async {
    final NotificationsState s = state;
    if (s is NotificationsLoaded) {
      emit(
          NotificationsLoaded(s.items.map((n) => n.id == id ? n.markRead(DateTime.now()) : n).toList(growable: false)));
    }
    await _markRead(id);
  }

  Future<void> markAllRead() async {
    final NotificationsState s = state;
    if (s is NotificationsLoaded) {
      final DateTime now = DateTime.now();
      emit(NotificationsLoaded(s.items.map((n) => n.markRead(now)).toList(growable: false)));
    }
    await _markAllRead(const NoParams());
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _sub?.cancel();
    await _liveSub?.cancel();
    return super.close();
  }
}
