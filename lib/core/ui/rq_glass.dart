import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The only blurred surface of the app. For things that float: the bottom bar,
/// sheets, the in-app notification. Never inside another [RqGlass].
///
/// It turns solid when the phone asks for high contrast, and for the rest of
/// the session once [GlassGuard] sees the device dropping frames. [builder] is
/// told which one it is, so the fill can be made opaque enough.
class RqGlass extends StatelessWidget {
  const RqGlass({
    required this.radius,
    required this.builder,
    this.enabled = true,
    this.strength = 1,
    super.key,
  });

  final BorderRadius radius;
  final bool enabled;

  /// 0 to 1, for a blur that grows while something slides in.
  final double strength;
  final Widget Function(BuildContext context, bool blurred) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: GlassGuard.solid,
        builder: (BuildContext context, bool solid, _) {
          final bool blurred =
              enabled && strength > 0 && !solid && !MediaQuery.highContrastOf(context);
          final Widget child = builder(context, blurred);
          return RepaintBoundary(
            child: ClipRRect(
              borderRadius: radius,
              child: blurred
                  ? BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 28 * strength, sigmaY: 28 * strength),
                      child: child,
                    )
                  : child,
            ),
          );
        },
      );
}

/// Watches frame times and gives up the blur on a phone that cannot afford it.
abstract final class GlassGuard {
  static final ValueNotifier<bool> solid = ValueNotifier<bool>(false);

  static const Duration _slow = Duration(milliseconds: 24);
  static const int _window = 120;
  static const int _limit = 30;
  static bool _watching = false;
  static int _frames = 0;
  static int _slowFrames = 0;

  /// Call once at start. Does nothing in debug, where every phone is slow.
  static void start() {
    if (kDebugMode || _watching) return;
    _watching = true;
    SchedulerBinding.instance.addTimingsCallback(onTimings);
  }

  @visibleForTesting
  static void onTimings(List<ui.FrameTiming> timings) =>
      record(timings.map((ui.FrameTiming t) => t.rasterDuration));

  /// A quarter of the last [_window] frames drawn too slowly turns glass off.
  @visibleForTesting
  static void record(Iterable<Duration> raster) {
    for (final Duration d in raster) {
      _frames++;
      if (d > _slow) _slowFrames++;
      if (_slowFrames >= _limit) {
        solid.value = true;
        if (_watching) {
          SchedulerBinding.instance.removeTimingsCallback(onTimings);
          _watching = false;
        }
        return;
      }
      if (_frames >= _window) _frames = _slowFrames = 0;
    }
  }

  @visibleForTesting
  static void reset() {
    _frames = _slowFrames = 0;
    solid.value = false;
  }
}
