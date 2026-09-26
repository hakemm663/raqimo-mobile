import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Shared motion primitives for the Home screen.
///
/// Everything here is presentational only. Two hard rules from CLAUDE.md §B7
/// are honoured throughout:
///  1. No [AnimationController] (or other expensive object) is ever created
///     inside `build()` — controllers live in `State` and are disposed.
///  2. The OS "reduce motion" setting ([MediaQueryData.disableAnimations]) is
///     respected: entrances, count-ups, progress fills and shimmer all fall
///     back to their static final frame.

/// Whether the OS "reduce motion" accessibility setting is enabled.
bool prefersReducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// A fade + slide-up entrance played once as a card mounts. [delay] staggers
/// siblings so a group of cards cascades in rather than popping together.
///
/// The controller is created in the [State] and disposed there; nothing
/// expensive is built in `build()`. Under reduced motion it renders the final
/// frame immediately.
class EntranceAnimator extends StatefulWidget {
  const EntranceAnimator({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 460),
    this.offsetY = 18,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Distance (logical px) the child slides up from as it fades in.
  final double offsetY;

  @override
  State<EntranceAnimator> createState() => _EntranceAnimatorState();
}

class _EntranceAnimatorState extends State<EntranceAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is available here (not in initState), so this is where we
    // decide whether to animate or snap to the end.
    if (_started) return;
    _started = true;
    if (prefersReducedMotion(context)) {
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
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
      animation: _curve,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: _curve.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - _curve.value)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Animates a 0→[value] fraction (rings, progress bars) with a controller-free
/// [TweenAnimationBuilder]. Re-animates smoothly when [value] changes and
/// snaps instantly under reduced motion.
class AnimatedFraction extends StatelessWidget {
  const AnimatedFraction({
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 950),
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final double value;
  final Widget Function(BuildContext context, double value) builder;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: prefersReducedMotion(context) ? Duration.zero : duration,
      curve: curve,
      builder: (BuildContext context, double v, _) => builder(context, v),
    );
  }
}

/// Wraps [child] (a set of neutral placeholder blocks) with a branded
/// blue→green highlight sweep — the shimmer used by every Home loading
/// skeleton. Controller lives in the [State]; under reduced motion the child
/// is shown as static grey blocks.
class BrandShimmer extends StatefulWidget {
  const BrandShimmer({required this.child, super.key});

  final Widget child;

  @override
  State<BrandShimmer> createState() => _BrandShimmerState();
}

class _BrandShimmerState extends State<BrandShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_running) return;
    _running = true;
    if (!prefersReducedMotion(context)) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (prefersReducedMotion(context)) return widget.child;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color highlightBlue =
        AppColors.glowBlue.withValues(alpha: isDark ? 0.30 : 0.22);
    final Color highlightGreen =
        AppColors.glowGreen.withValues(alpha: isDark ? 0.30 : 0.22);
    // The sweep repaints every frame while a skeleton is on screen; isolate it
    // in its own layer so it never invalidates neighbouring cards/rows.
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double dx = _controller.value * 2 - 1; // -1 → 1
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(dx - 1, 0),
              end: Alignment(dx + 1, 0),
              colors: <Color>[
                Colors.transparent,
                highlightBlue,
                highlightGreen,
                Colors.transparent,
              ],
              stops: const <double>[0.30, 0.46, 0.54, 0.70],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      ),
    );
  }
}

/// A single neutral placeholder block for skeletons. Sized like the real
/// content it stands in for so the card keeps its shape while loading.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    this.width,
    this.height = 14,
    this.radius = 8,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A card-shaped shimmer skeleton wrapper: neutral surface + border matching
/// the real [Card], with its [children] swept by the [BrandShimmer].
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    required this.children,
    this.padding = const EdgeInsets.all(16),
    this.crossAxisAlignment = CrossAxisAlignment.start,
    super.key,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Padding(
        padding: padding,
        child: BrandShimmer(
          child: Column(
            crossAxisAlignment: crossAxisAlignment,
            children: children,
          ),
        ),
      ),
    );
  }
}
