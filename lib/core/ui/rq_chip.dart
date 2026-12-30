import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A pill selector / filter chip. Selected state uses a brand-teal glass fill;
/// unselected is a soft-bordered surface. Copy comes from [label]. Meets the
/// 48dp touch target via a minimum tap height.
class RqChip extends StatelessWidget {
  const RqChip({
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg = selected
        ? AppColors.brandTeal.ink(context)
        : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final Color border =
        selected ? AppColors.brandTeal.withValues(alpha: 0.5) : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final Color fill = selected ? AppColors.brandTeal.withValues(alpha: isDark ? 0.18 : 0.12) : Colors.transparent;
    final BorderRadius radius = BorderRadius.circular(AppRadius.pill);

    // A chip hugs its label — no `alignment` on the box (that would expand it to
    // fill the parent width and break a Wrap). Height comes from the min-height
    // constraint + centered row, so the tap target stays ~48dp.
    final Widget chip = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(child: Text(label, style: AppTextStyles.caption.copyWith(color: fg))),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: semanticLabel ?? label,
      child: onTap == null
          ? chip
          : Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, borderRadius: radius, child: chip),
            ),
    );
  }
}
