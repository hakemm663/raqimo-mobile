import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'rq_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A segmented control (iOS-style) for choosing one of a few short options. The
/// Raqimo gradient slides behind the selected one. Copy comes from [segments];
/// [icons] adds a picture before each. Minimum 48dp tall.
class RqSegmented extends StatelessWidget {
  const RqSegmented({
    required this.segments,
    required this.index,
    required this.onChanged,
    this.icons,
    super.key,
  });

  final List<String> segments;
  final int index;
  final ValueChanged<int> onChanged;
  final List<IconData>? icons;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Duration slide = RqMotion.of(context, RqMotion.capsule);
    final int n = segments.length;
    return Container(
      height: AppSpacing.minTouchTarget,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Stack(children: <Widget>[
        AnimatedAlign(
          duration: slide,
          curve: RqMotion.standard,
          alignment: AlignmentDirectional(n == 1 ? 0 : index * 2 / (n - 1) - 1, 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                // The darker brand gradient: white text stays readable on it.
                gradient: const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight, colors: AppColors.heroCardGradient),
                borderRadius: BorderRadius.circular(AppRadius.sm + 2),
              ),
            ),
          ),
        ),
        Row(children: <Widget>[
          for (int i = 0; i < n; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: segments[i],
                excludeSemantics: true,
                onTap: () => onChanged(i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      if (icons != null) ...<Widget>[
                        Icon(icons![i], size: 20, color: i == index ? Colors.white : fg),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Flexible(
                        child: AnimatedDefaultTextStyle(
                          duration: slide,
                          style: AppTextStyles.caption
                              .copyWith(color: i == index ? Colors.white : fg, fontWeight: FontWeight.w600),
                          child: Text(segments[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}
