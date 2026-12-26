import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// A tappable card that gives every pressable container a consistent
/// press animation and haptic signature.
///
/// On tap-down the card:
///   1. Fires a light haptic impact.
///   2. Scales down to 0.97 (unless [MediaQuery.disableAnimations] is set).
///   3. Applies a brand-tinted highlight through the [InkWell].
///
/// On tap-up / tap-cancel the card springs back to 1.0 scale.
///
/// Usage:
/// ```dart
/// PressableCard(
///   onTap: () => ...,
///   child: SomeContent(),
/// )
/// ```
class PressableCard extends StatefulWidget {
  const PressableCard({
    required this.child,
    this.onTap,
    this.onLongPress,
    /// Corner radius of the card surface.
    this.radius = 14.0,
    /// Outer margin — provides the list spacing without an extra Padding.
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    /// Inner padding between the card edge and [child].
    this.padding = const EdgeInsets.all(12),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double radius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _pressed = false;

  void _onDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() => _pressed = true);
  }

  void _onUp([TapUpDetails? _]) {
    if (!mounted) return;
    setState(() => _pressed = false);
  }

  void _onCancel() {
    if (!mounted) return;
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double scale = (_pressed && !reduceMotion) ? 0.97 : 1.0;

    return Padding(
      padding: widget.margin,
      child: GestureDetector(
        onTapDown: _onDown,
        onTapUp: _onUp,
        onTapCancel: _onCancel,
        // Use behavior so the gesture is recognised over the whole card.
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Material(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(widget.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.radius),
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              // Subtle brand tint on press — visible in addition to the default ripple.
              highlightColor:
                  AppColors.brandBlue.withValues(alpha: isDark ? 0.10 : 0.07),
              child: Container(
                padding: widget.padding,
                // v2 glass: soft top highlight + cyan hairline, like the web cards.
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.white.withValues(alpha: isDark ? 0.045 : 0.6),
                      Colors.white.withValues(alpha: isDark ? 0.012 : 0.2),
                    ],
                  ),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
