import 'dart:async';
import 'dart:collection';

/// A notification to show as an in-app banner (the Raqimo banner that slides
/// from the top while the app is open, instead of the system one).
///
/// Lives in `core/live` so both the push service (core) and the notifications
/// data layer can feed it without a presentation-layer import; the banner host
/// widget in the notifications feature reads it.
class NotificationBanner {
  const NotificationBanner({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    this.route,
    this.invoiceId,
    this.entityId,
    this.action,
    this.businessId,
  });

  /// `notification_id` — used to mark the row read on tap and to dedupe the
  /// same event arriving twice (push AND Realtime).
  final String id;
  final String type;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String? route;
  final String? invoiceId;
  final String? entityId;
  final String? action;

  /// The business the news is about; tapping switches to it when needed.
  final String? businessId;
}

/// App-wide queue of in-app banners, shown one at a time by the host widget.
///
/// Dedupes by [NotificationBanner.id]: an id already shown this session is
/// ignored, so a push and the matching Realtime row never show two banners.
/// Registered as a single instance in `core/di`.
class NotificationBannerBus {
  final StreamController<NotificationBanner> _controller =
      StreamController<NotificationBanner>.broadcast();

  /// Ids already enqueued this session — bounded so it cannot grow without end.
  final Queue<String> _seen = Queue<String>();
  static const int _seenLimit = 500;

  /// False for a kind of news the person switched off.
  bool Function(String type)? wants;

  /// Shows the news as a notification of the phone. False: it could not, so it
  /// becomes a banner inside the app.
  Future<bool> Function(NotificationBanner banner)? showOnPhone;

  Stream<NotificationBanner> get stream => _controller.stream;

  /// Enqueues [banner] unless its id was already shown. Returns true when it
  /// was accepted (new), false when it was a duplicate.
  bool show(NotificationBanner banner) {
    if (_controller.isClosed) return false;
    if (_seen.contains(banner.id)) return false;
    _seen.addLast(banner.id);
    while (_seen.length > _seenLimit) {
      _seen.removeFirst();
    }
    if (!(wants?.call(banner.type) ?? true)) return true;
    final Future<bool> Function(NotificationBanner)? phone = showOnPhone;
    if (phone == null) {
      _controller.add(banner);
    } else {
      unawaited(phone(banner).then((bool shown) {
        if (!shown && !_controller.isClosed) _controller.add(banner);
      }));
    }
    return true;
  }

  /// Whether [id] has already been shown — lets other arrival paths skip work.
  bool alreadyShown(String id) => _seen.contains(id);

  void dispose() => _controller.close();
}
