import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The Raqimo bar button: a rounded square of brand glass (blue to green) with
/// a hairline light edge. Used for every action in the top bars, so they match
/// the bottom bar. The tappable area is 48 dp around the 42 dp square.
class RqIconChip extends StatelessWidget {
  const RqIconChip({
    required this.child,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  /// An [Icon] (20 dp) or a two-letter label.
  final Widget child;
  final String tooltip;

  /// Null while the action can't be used: the chip fades and ignores taps.
  final VoidCallback? onTap;

  static const double size = 42;
  static final BorderRadius radius = BorderRadius.circular(13);

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          enabled: onTap != null,
          label: tooltip,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Opacity(
                opacity: onTap == null ? 0.45 : 1,
                child: RqIconChipFace(child: child),
              ),
            ),
          ),
        ),
      );
}

/// The look of [RqIconChip] without a tap of its own: for a menu button, or a
/// spinner while the action runs. Same 48 dp box, so nothing moves.
class RqIconChipFace extends StatelessWidget {
  const RqIconChipFace({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.brandBlueDeep;
    final double tint = isDark ? 0.38 : 0.20;
    return SizedBox.square(
      dimension: AppSpacing.minTouchTarget,
      child: Center(
        child: Container(
          width: RqIconChip.size,
          height: RqIconChip.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: RqIconChip.radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                AppColors.heroGradient.first.withValues(alpha: tint),
                AppColors.heroGradient.last.withValues(alpha: tint),
              ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.18)
                  : AppColors.brandBlue.withValues(alpha: 0.22),
            ),
          ),
          child: IconTheme(
            data: IconThemeData(color: fg, size: 20),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                  color: fg, fontSize: 13, fontWeight: FontWeight.w700),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
