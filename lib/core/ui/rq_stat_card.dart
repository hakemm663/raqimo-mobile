import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'rq_card.dart';
import 'rq_icon_tile.dart';

/// Direction of a stat trend. Colour is assigned by direction (up = positive,
/// down = negative) — never by a red/green pair alone, always with the label.
enum RqTrendDirection { up, down, flat }

/// A trend pill shown on an [RqStatCard]. [label] is caller-supplied copy
/// (e.g. "+12%") — no number formatting happens here.
class RqTrend {
  const RqTrend({required this.label, required this.direction});

  final String label;
  final RqTrendDirection direction;
}

/// A single headline metric: a label, a value (already formatted by the
/// backend / caller as a string) and an optional [trend]. The value uses
/// tabular figures so it never jitters and columns align.
class RqStatCard extends StatelessWidget {
  const RqStatCard({
    required this.label,
    required this.value,
    this.trend,
    this.icon,
    this.iconColor = AppColors.brandBlue,
    this.valueColor,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final RqTrend? trend;
  final IconData? icon;

  /// Meaning of the metric, used for the icon's container.
  final Color iconColor;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color primary = valueColor?.ink(context) ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return RqCard(
      onTap: onTap,
      semanticLabel: '$label: $value${trend != null ? ', ${trend!.label}' : ''}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                RqIconTile(icon: icon, color: iconColor, size: 32),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(color: secondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Money is never cut and never wraps between number and currency:
          // one line, scaled down to fit the card width. Figures run left to right;
          // a value with Arabic words ("3 س 15 د") keeps the page's direction.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                textDirection: Bidi.hasAnyRtl(value) ? null : TextDirection.ltr,
                style: AppTextStyles.metricValue.copyWith(color: primary),
              ),
            ),
          ),
          if (trend != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            _TrendPill(trend: trend!),
          ],
        ],
      ),
    );
  }
}

class _TrendPill extends StatelessWidget {
  const _TrendPill({required this.trend});

  final RqTrend trend;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (trend.direction) {
      RqTrendDirection.up => (AppColors.positive, Icons.arrow_upward_rounded),
      RqTrendDirection.down => (AppColors.negative, Icons.arrow_downward_rounded),
      RqTrendDirection.flat => (
          Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          Icons.remove_rounded,
        ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpacing.xxs),
        // Signs/percent stay attached to the digits (forced LTR) so Arabic
        // never renders "+12%" as "12%+".
        Text(
          trend.label,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.caption.copyWith(color: color.ink(context)),
        ),
      ],
    );
  }
}
