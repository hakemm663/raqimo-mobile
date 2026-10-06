import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/app_notification.dart';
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
  NotificationsCubit(this._get, this._markRead, this._markAllRead, this._register, this._unregister, this._watch)
      : super(const NotificationsInitial());

  final GetNotifications _get;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;
  final RegisterPushDevice _register;
  final UnregisterPushDevice _unregister;
  final WatchPushes _watch;
  StreamSubscription<void>? _sub;

  /// Call once signed in with a business: loads the inbox, registers for push.
  Future<void> start() async {
    _sub ??= _watch().listen((_) => load());
    await load();
    await _register(const NoParams());
  }

  /// Before signing out: stop pushes to this device (needs the session).
  Future<void> unregisterDevice() async => _unregister(const NoParams());

  /// After sign-out: forget the previous account's inbox.
  Future<void> reset() async {
    await _sub?.cancel();
    _sub = null;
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

  Future<void> markRead(String id) async {
    final NotificationsState s = state;
    if (s is NotificationsLoaded) {
      emit(NotificationsLoaded(s.items.map((n) => n.id == id ? n.markRead(DateTime.now()) : n).toList(growable: false)));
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
    await _sub?.cancel();
    return super.close();
  }
}
