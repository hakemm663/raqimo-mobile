import 'package:flutter/foundation.dart';

/// One-shot start-up stopwatch so the lead can measure, on a real phone in
/// profile mode, how fast a returning user reaches a usable Home from the
/// saved copy — the thing the speed work is about.
///
/// No personal data is ever printed, only a millisecond count. Silent in
/// release builds.
abstract final class StartupTrace {
  static int? _startMs;
  static bool _savedHomeLogged = false;

  /// Call at the very top of `main()`, before any async work.
  static void markProcessStart() {
    _startMs ??= DateTime.now().millisecondsSinceEpoch;
  }

  /// Call the first time saved Home figures are shown. Prints once.
  static void markSavedHomeVisible() {
    if (_savedHomeLogged || _startMs == null) return;
    _savedHomeLogged = true;
    if (kReleaseMode) return;
    final int ms = DateTime.now().millisecondsSinceEpoch - _startMs!;
    debugPrint('raqimo: saved home visible in $ms ms');
  }
}
