import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Semantic tone of an [RqStatusBadge].
enum RqStatusTone { positive, warning, danger, info, neutral }

/// A status pill with a leading state dot — e.g. Paid / Pending / Overdue.
/// Distinct from [RqBadge] (a count/tag): this reads as a lifecycle state. Copy
/// and tone are passed in; colour never stands alone (the label is always
/// present), so it stays readable for colour-blind users.
class RqStatusBadge extends StatelessWidget {
  const RqStatusBadge({
    required this.label,
    this.tone = RqStatusTone.neutral,
    super.key,
  });

  final String label;
  final RqStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accent = switch (tone) {
      RqStatusTone.positive => AppColors.positive,
      RqStatusTone.warning => AppColors.warning,
      RqStatusTone.danger => AppColors.negative,
      RqStatusTone.info => AppColors.info,
      RqStatusTone.neutral => isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: accent.ink(context),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
