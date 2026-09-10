import 'dart:async';
import 'package:flutter/foundation.dart';

/// Adapts a Stream (here, a Cubit's state stream) into the Listenable
/// go_router's `refreshListenable` expects, so the router re-evaluates
/// `redirect` on every auth state change. Standard go_router idiom.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
