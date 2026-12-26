import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A shimmering placeholder block shown while content loads. The shimmer stops
/// (a static block) when reduce-motion is on. Controller is created in
/// [initState] and disposed in [dispose] — never in build.
class RqSkeleton extends StatefulWidget {
  const RqSkeleton({
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  /// A one-line text placeholder.
  const RqSkeleton.line({double? width, double height = 14, Key? key})
      : this(width: width, height: height, radius: AppRadius.sm, key: key);

  /// A circular placeholder (avatar).
  const RqSkeleton.circle({double size = 40, Key? key})
      : this(
          width: size,
          height: size,
          shape: BoxShape.circle,
          key: key,
        );

  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;

  @override
  State<RqSkeleton> createState() => _RqSkeletonState();
}

class _RqSkeletonState extends State<RqSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // In light mode the inset fill (#F1F5F9) is nearly the page colour, so the
    // skeleton would vanish — use a visibly darker ink tint instead.
    final Color base = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFF0B1220).withValues(alpha: 0.13);
    final Color highlight = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFF0B1220).withValues(alpha: 0.04);
    final bool circle = widget.shape == BoxShape.circle;

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double t = _controller.value;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: base,
              shape: widget.shape,
              borderRadius:
                  circle ? null : BorderRadius.circular(widget.radius),
              gradient: _controller.isAnimating
                  ? LinearGradient(
                      begin: Alignment(-1 - 2 * (1 - t), 0),
                      end: Alignment(1 - 2 * (1 - t) + 1, 0),
                      colors: <Color>[base, highlight, base],
                      stops: const <double>[0.35, 0.5, 0.65],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// A convenience column of skeleton lines for list placeholders.
class RqSkeletonList extends StatelessWidget {
  const RqSkeletonList({this.lines = 4, super.key});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List<Widget>.generate(
        lines,
        (int i) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: RqSkeleton.line(width: i.isEven ? null : 180),
        ),
      ),
    );
  }
}

/// A whole page while it loads: [hero] for a page with one big card on top,
/// otherwise a list. It fills the page and does not scroll.
class RqSkeletonPage extends StatelessWidget {
  const RqSkeletonPage({this.hero = false, super.key});
  final bool hero;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        primary: false,
        padding: AppSpacing.page,
        children: <Widget>[
          if (hero) ...const <Widget>[
            RqSkeleton(height: 150, radius: 24),
            SizedBox(height: AppSpacing.xl),
          ],
          for (int i = 0; i < (hero ? 5 : 8); i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Row(children: <Widget>[
                const RqSkeleton(width: 44, height: 44, radius: 14),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    FractionallySizedBox(widthFactor: i.isEven ? 0.7 : 0.55, child: const RqSkeleton.line()),
                    const SizedBox(height: AppSpacing.sm),
                    FractionallySizedBox(widthFactor: i.isEven ? 0.45 : 0.35, child: const RqSkeleton.line(height: 11)),
                  ]),
                ),
                const SizedBox(width: AppSpacing.xl),
                const RqSkeleton.line(width: 52),
              ]),
            ),
        ],
      );
}
