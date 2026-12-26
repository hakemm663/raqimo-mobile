/// Route names for the POS / Cashier feature.
///
/// Add these to lib/core/router/app_router.dart when connecting screens.
/// Only the coordinator edits app_router.dart.
abstract final class PosRoutes {
  /// Full-screen cashier page — no bottom navigation bar.
  static const String cashier = '/pos/cashier';
}
