import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/push/notification_route.dart';
import '../../../../core/live/live_bus.dart';
import '../../../../core/live/notification_banner.dart';
import '../../domain/entities/live_notification.dart';

/// The live notifications socket, behind an interface so the repository and its
/// tests don't depend on Supabase directly.
abstract interface class NotificationsRealtimeDataSource {
  /// Active-business inserts, for the inbox to merge live.
  Stream<LiveNotification> get inserts;

  /// Opens the socket for the current user. Idempotent; a no-op when signed
  /// out, already connected, or push/Realtime is unavailable.
  void start();

  /// Closes the socket (sign-out, or app sent to background).
  void stop();
}

/// Owns the live notifications socket: a Supabase Realtime subscription to
/// INSERTs on `public.notifications` for the signed-in user, exactly as the
/// web does (`os-notif-<userId>`, filtered `user_id=eq.<id>`; RLS keeps it to
/// this user's rows). Realtime is used for this one table only.
///
/// On each insert it:
///   • publishes a page-refresh on the [LiveBus] (active business only),
///   • enqueues a Raqimo in-app banner on the [NotificationBannerBus]
///     (which dedupes against the matching foreground push),
///   • emits the row on [inserts] so the inbox merges it with no round trip.
///
/// Rows of another business are dropped: the mobile inbox is business-scoped
/// (its API call is scoped by `x-business-id`), so they neither refresh a page
/// nor show a banner here.
class NotificationsRealtimeDataSourceImpl
    implements NotificationsRealtimeDataSource {
  NotificationsRealtimeDataSourceImpl(
    this._client,
    this._liveBus,
    this._bannerBus,
    this._activeBusinessId,
  );

  /// Resolved lazily (on start/stop) so merely constructing this source never
  /// touches `Supabase.instance` — which isn't initialised in unit tests.
  final SupabaseClient Function() _client;
  final LiveBus _liveBus;
  final NotificationBannerBus _bannerBus;

  /// The active business id, read lazily so a business switch is reflected.
  final String? Function() _activeBusinessId;

  RealtimeChannel? _channel;
  final StreamController<LiveNotification> _controller =
      StreamController<LiveNotification>.broadcast();

  /// Active-business inserts, for the inbox to merge live.
  @override
  Stream<LiveNotification> get inserts => _controller.stream;

  bool get isConnected => _channel != null;

  /// Opens the socket for the current user. Idempotent; a no-op when signed
  /// out or already connected.
  @override
  void start() {
    if (_channel != null) return;
    final SupabaseClient supabase = _client();
    final String? uid = supabase.auth.currentUser?.id;
    if (uid == null) return;
    final RealtimeChannel channel = supabase
        .channel('os-notif-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (PostgresChangePayload payload) =>
              _onInsert(payload.newRecord),
        )
      ..subscribe();
    _channel = channel;
  }

  /// Closes the socket. Used on sign-out and when the app goes to background.
  @override
  void stop() {
    final RealtimeChannel? channel = _channel;
    _channel = null;
    if (channel != null) {
      // Fire-and-forget: removal is a network round trip we don't await.
      unawaited(_client().removeChannel(channel));
    }
  }

  void dispose() {
    stop();
    _controller.close();
  }

  void _onInsert(Map<String, dynamic> row) {
    final LiveNotification? n = _parse(row);
    if (n == null) return;
    final String? active = _activeBusinessId();
    final bool sameBusiness =
        n.businessId == null || active == null || n.businessId == active;
    if (!sameBusiness) return;

    _controller.add(n);
    final bool isNew = _bannerBus.show(NotificationBanner(
      id: n.id,
      type: n.type,
      titleEn: n.titleEn,
      titleAr: n.titleAr,
      bodyEn: n.bodyEn,
      bodyAr: n.bodyAr,
      route: n.route,
      invoiceId: n.invoiceId,
      entityId: n.entityId,
      action: n.action,
      businessId: n.businessId,
    ));
    // The push for the same news may have refreshed the pages already.
    if (isNew && n.route != null && n.route!.isNotEmpty) {
      _liveBus.publish(n.route!, <String>[n.id]);
    }
  }

  /// Parses a `public.notifications` row (same shape the inbox API returns).
  /// Returns null when the row has no id.
  static LiveNotification? _parse(Map<String, dynamic> row) {
    final Object? id = row['id'];
    if (id is! String || id.isEmpty) return null;
    final Map<String, dynamic> data = (row['data'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    String? str(Object? v) => v?.toString();
    return LiveNotification(
      id: id,
      type: (row['type'] ?? data['type'] ?? '').toString(),
      route: str(data['route']),
      businessId: str(row['business_id']),
      titleEn: (row['title_en'] ?? row['title'] ?? '').toString(),
      titleAr: (row['title_ar'] ?? row['title_en'] ?? row['title'] ?? '').toString(),
      bodyEn: (row['body_en'] ?? row['body'] ?? '').toString(),
      bodyAr: (row['body_ar'] ?? row['body_en'] ?? row['body'] ?? '').toString(),
      invoiceId: str(data['invoice_id']),
      invoiceNumber: str(data['invoice_number']),
      entityId: notificationEntityId(data),
      action: str(data['action']),
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
    );
  }
}
