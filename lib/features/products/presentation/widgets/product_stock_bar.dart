import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A thin horizontal bar showing stock level, capped to 100 % of threshold × 2.
/// Amber when low or out; teal when healthy.
class ProductStockBar extends StatelessWidget {
  const ProductStockBar({
    required this.qty,
    required this.threshold,
    this.isOut = false,
    this.height = 3,
    super.key,
  });

  final double qty;
  final int threshold;
  final bool isOut;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color track = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    // Out of stock is amber/neutral (not red — red is only for deleting/errors).
    final Color fill = isOut || qty <= threshold
        ? AppColors.warning
        : AppColors.brandTeal;

    // Show up to 2× the threshold as "full"; anything beyond clips at 100 %.
    final double fraction = threshold > 0
        ? (qty / (threshold * 2.0)).clamp(0.0, 1.0)
        : (qty > 0 ? 1.0 : 0.0);

    return LayoutBuilder(
      builder: (_, BoxConstraints c) {
        final double w = c.maxWidth;
        return Stack(children: <Widget>[
          Container(
              height: height,
              width: w,
              decoration: BoxDecoration(
                color: track,
                borderRadius: BorderRadius.circular(height / 2),
              )),
          Container(
              height: height,
              width: w * fraction,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(height / 2),
              )),
        ]);
      },
    );
  }
}

