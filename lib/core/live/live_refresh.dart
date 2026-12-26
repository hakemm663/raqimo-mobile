import 'dart:async';

import 'package:flutter/widgets.dart';

import '../di/injection.dart';
import 'live_bus.dart';

/// Listens to the [LiveBus] and calls [onNews] when a live change lands on one
/// of [routes]. Bursts (several INSERTs in a row) are coalesced into a single
/// callback so a screen refreshes once, not once per row.
///
/// The lead places one of these around Home, Sales, Deliveries and Tasks with
/// the routes each cares about, e.g.
/// `LiveRefresh(routes: {'home', 'invoices'}, onNews: () => cubit.refresh(), child: …)`.
class LiveRefresh extends StatefulWidget {
  const LiveRefresh({
    required this.routes,
    required this.onNews,
    required this.child,
    this.bus,
    this.window = const Duration(milliseconds: 350),
    super.key,
  });

  /// The backend routes this screen reflects. A live event on any of them
  /// triggers [onNews].
  final Set<String> routes;

  /// Called (coalesced) when matching news arrives. Should refresh quietly.
  final VoidCallback onNews;

  /// The app's bus unless a test passes its own.
  final LiveBus? bus;

  /// How long to wait after the first matching event before firing, so a burst
  /// collapses into one refresh.
  final Duration window;

  final Widget child;

  @override
  State<LiveRefresh> createState() => _LiveRefreshState();
}

class _LiveRefreshState extends State<LiveRefresh> {
  StreamSubscription<LiveRefreshEvent>? _sub;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final LiveBus? bus = widget.bus ?? (getIt.isRegistered<LiveBus>() ? getIt<LiveBus>() : null);
    _sub = bus?.stream.listen(_onEvent);
  }

  void _onEvent(LiveRefreshEvent event) {
    if (!widget.routes.contains(event.route)) return;
    _debounce?.cancel();
    _debounce = Timer(widget.window, () {
      if (mounted) widget.onNews();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
