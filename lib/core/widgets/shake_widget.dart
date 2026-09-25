import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps [child] and plays a short horizontal shake whenever [shakeTrigger]
/// changes to a new value. Drive it from a BlocListener by incrementing a
/// counter on each failure — a value change (not a specific number) is what
/// fires the animation, so repeated failures re-shake every time.
///
/// Lives in core/ because both auth and other forms reuse the "wrong input"
/// nudge (see CLAUDE.md "Shared Code"). Presentation only.
class ShakeWidget extends StatefulWidget {
  const ShakeWidget({
    required this.shakeTrigger,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.offset = 10,
    this.haptic = true,
    super.key,
  });

  /// Change this value to trigger a shake.
  final int shakeTrigger;
  final Widget child;
  final Duration duration;

  /// Peak horizontal displacement in logical pixels.
  final double offset;

  /// Fire a light haptic when the shake starts.
  final bool haptic;

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didUpdateWidget(covariant ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger) {
      if (widget.haptic) HapticFeedback.lightImpact();
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        // Damped oscillation: a few cycles that decay to zero so it settles
        // cleanly instead of stopping mid-swing.
        final double t = _controller.value;
        final double dx = math.sin(t * math.pi * 6) * widget.offset * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}
