import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Tone of an [RqBadge].
enum RqBadgeVariant { neutral, brand, positive, warning, danger }

/// A small status/count pill. Copy comes from [label]. Colour is a soft tint of
/// the variant accent so it reads in both themes.
class RqBadge extends StatelessWidget {
  const RqBadge({
    required this.label,
    this.variant = RqBadgeVariant.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final RqBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accent = switch (variant) {
      RqBadgeVariant.neutral => isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      RqBadgeVariant.brand => AppColors.brand,
      RqBadgeVariant.positive => AppColors.positive,
      RqBadgeVariant.warning => AppColors.warning,
      RqBadgeVariant.danger => AppColors.negative,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.20 : 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: accent.ink(context)),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: accent.ink(context),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
