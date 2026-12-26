import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'rq_motion.dart';
import '../theme/app_spacing.dart';

/// Surface container of the design system. Neutral card colour, soft hairline
/// border (never a hard white line). When [onTap] is set the border lights
/// softly in blue-teal while pressed; the lift is skipped under reduce-motion.
class RqCard extends StatefulWidget {
  const RqCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  State<RqCard> createState() => _RqCardState();
}

class _RqCardState extends State<RqCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius = BorderRadius.circular(AppRadius.card);
    final Color baseBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color onCard =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    // Background colour AND the default text/icon colour both come from the same
    // `isDark` in this one build, so they change together on a theme switch —
    // the card never shows unreadable text mid-animation (the ancestor
    // DefaultTextStyle alone would lag behind MaterialApp's theme tween).
    final Widget surface = DecoratedBox(
      decoration: BoxDecoration(color: cardColor, borderRadius: radius),
      child: TweenAnimationBuilder<double>(
        duration: RqMotion.of(context, RqMotion.fast),
        curve: RqMotion.standard,
        tween: Tween<double>(begin: 0, end: _pressed ? 1 : 0),
        builder: (BuildContext context, double t, Widget? child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: Color.lerp(baseBorder, AppColors.pressBorder, t)!,
            ),
          ),
          child: child,
        ),
        child: Padding(
          padding: widget.padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: onCard),
            child: IconTheme.merge(
              data: IconThemeData(color: onCard),
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    if (widget.onTap == null) {
      return widget.semanticLabel == null
          ? surface
          : Semantics(label: widget.semanticLabel, container: true, child: surface);
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: RqPressScale(child: surface),
      ),
    );
  }
}
