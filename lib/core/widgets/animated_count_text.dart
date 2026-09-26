import 'package:flutter/material.dart';
import '../utils/money_formatter.dart';

/// A number that counts up (or down) to its target whenever the value
/// changes — the "live, syncing" feel the dashboard/reports rely on.
///
/// Drives a [TweenAnimationBuilder] from the previous value to the new one,
/// so updates after a refresh animate instead of snapping. Use [formatter]
/// to control how the running value is rendered (money, plain int, etc.).
class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    required this.value,
    required this.formatter,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
    this.textAlign,
    super.key,
  });

  /// Money convenience: counts up and renders via [formatMoney].
  factory AnimatedCountText.money(
    double value, {
    String currencyCode = 'EGP',
    TextStyle? style,
    Duration duration = const Duration(milliseconds: 900),
    Key? key,
  }) {
    return AnimatedCountText(
      key: key,
      value: value,
      duration: duration,
      style: style,
      formatter: (double v) => formatMoney(v, currencyCode: currencyCode),
    );
  }

  final double value;
  final String Function(double) formatter;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    // Respect the OS "reduce motion" accessibility setting: snap straight to
    // the final value instead of counting up.
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    // The text repaints on every tween frame; isolate it in its own layer so
    // a counting number never forces its surrounding card to repaint too.
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        // Animate from 0 on first build, then between successive values.
        tween: Tween<double>(begin: 0, end: value),
        duration: reduceMotion ? Duration.zero : duration,
        curve: curve,
        builder: (BuildContext context, double animated, _) {
          return Text(formatter(animated), style: style, textAlign: textAlign);
        },
      ),
    );
  }
}
