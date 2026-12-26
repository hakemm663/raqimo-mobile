import 'dart:async';

/// One live refresh signal: the backend route that changed and the id(s) of the
/// notification(s) that carried the news.
typedef LiveRefreshEvent = ({String route, List<String> ids});

/// App-wide bus for "something on this route just changed, refresh it".
///
/// The data layer publishes here when a Supabase Realtime INSERT (or a
/// foreground push) arrives for the active business. Screens listen through a
/// [LiveRefresh] widget and refresh themselves quietly — no full reload, no
/// skeleton. Carries only the route and notification id(s); never any record
/// data (that stays in each feature's own layer).
///
/// Registered as a single instance in `core/di`.
class LiveBus {
  final StreamController<LiveRefreshEvent> _controller =
      StreamController<LiveRefreshEvent>.broadcast();

  Stream<LiveRefreshEvent> get stream => _controller.stream;

  void publish(String route, List<String> ids) {
    if (_controller.isClosed) return;
    _controller.add((route: route, ids: ids));
  }

  void dispose() => _controller.close();
}
