import 'package:flutter/widgets.dart';

/// Every duration and curve of the app, and the small effects built on them.
/// Pages use these names, never a `Duration(milliseconds: …)` of their own.
/// Everything is off when the phone asks for reduced motion.
abstract final class RqMotion {
  /// Finger down on a card or button.
  static const Duration press = Duration(milliseconds: 90);
  static const double pressScale = 0.97;

  /// Small state changes: borders, chips, segments.
  static const Duration fast = Duration(milliseconds: 150);

  /// The capsule of the bottom bar.
  static const Duration capsule = Duration(milliseconds: 220);

  /// The title over a tab's icon: comes, stays, fades.
  static const Duration tabTitle = Duration(milliseconds: 1500);
  static const Duration pageIn = Duration(milliseconds: 280);
  static const Duration pageOut = Duration(milliseconds: 220);

  /// First load of a list: rows fade in and rise, one after the other.
  static const Duration row = Duration(milliseconds: 220);
  static const Duration rowGap = Duration(milliseconds: 30);
  static const double rowRise = 8;
  static const int rowLimit = 6;

  static const Duration money = Duration(milliseconds: 500);
  static const Duration chart = Duration(milliseconds: 600);

  /// The film at every start, and how it leaves.
  static const Duration intro = Duration(milliseconds: 2600);
  static const Duration introOut = Duration(milliseconds: 320);

  /// One round of the small scenes of the onboarding.
  static const Duration scene = Duration(seconds: 7);

  /// The in-app notification: slide, and how long it stays.
  static const Duration banner = Duration(milliseconds: 260);
  static const Duration bannerStay = Duration(seconds: 4);

  static const Curve standard = Curves.easeOutCubic;

  /// A light spring: passes the target by a hair and settles.
  static const Curve spring = Cubic(0.3, 1.25, 0.5, 1);

  static bool enabled(BuildContext context) =>
      !MediaQuery.disableAnimationsOf(context);

  /// [d], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration d) =>
      enabled(context) ? d : Duration.zero;
}

/// Shrinks its child slightly while a finger is on it. It only watches the
/// touch; the child keeps its own tap handling.
class RqPressScale extends StatefulWidget {
  const RqPressScale({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<RqPressScale> createState() => _RqPressScaleState();
}

class _RqPressScaleState extends State<RqPressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && (widget.enabled || !down)) {
      setState(() => _down = down);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down && RqMotion.enabled(context) ? RqMotion.pressScale : 1,
          duration: RqMotion.of(context, RqMotion.press),
          curve: RqMotion.standard,
          child: widget.child,
        ),
      );
}

/// Fades a row in and lifts it into place, once, when it is first built.
/// Rows after [RqMotion.rowLimit] appear at once. Set [animate] false for rows
/// that come from a refresh or a saved copy.
class RqRise extends StatelessWidget {
  const RqRise({
    required this.index,
    required this.child,
    this.animate = true,
    super.key,
  });

  final int index;
  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate || index >= RqMotion.rowLimit || !RqMotion.enabled(context)) {
      return child;
    }
    final Duration total = RqMotion.row + RqMotion.rowGap * index;
    final double start =
        (RqMotion.rowGap * index).inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: RqMotion.standard),
      builder: (_, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, RqMotion.rowRise * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Counts an amount up from zero, once. Later changes appear at once.
class RqCountUp extends StatefulWidget {
  const RqCountUp({required this.value, required this.builder, super.key});

  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  State<RqCountUp> createState() => _RqCountUpState();
}

class _RqCountUpState extends State<RqCountUp> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    if (_done || !RqMotion.enabled(context)) {
      return widget.builder(context, widget.value);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: RqMotion.money,
      curve: RqMotion.standard,
      onEnd: () => setState(() => _done = true),
      // Whole numbers on the way, the exact amount at the end.
      builder: (BuildContext context, double t, _) => widget.builder(
          context, t == 1 ? widget.value : (widget.value * t).roundToDouble()),
    );
  }
}
