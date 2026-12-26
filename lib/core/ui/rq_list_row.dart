import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A tappable list row: optional leading widget, title, optional subtitle, and
/// either a [trailing] widget or [trailingText]. A chevron is shown for
/// navigation rows (RTL-aware). Minimum height is a 48dp touch target.
class RqListRow extends StatelessWidget {
  const RqListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.showChevron = true,
    this.semanticLabel,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool showChevron;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color primary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    // At large text sizes an amount beside the title leaves it no room, so it
    // goes under it.
    final bool stacked = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.bodyStrong.copyWith(color: primary),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.caption.copyWith(color: secondary),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  if (stacked && trailingText != null)
                    Text(trailingText!, style: AppTextStyles.body.copyWith(color: primary)),
                ],
              ),
            ),
            if (!stacked && trailingText != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              // Inflexible so the Expanded title takes ALL the free space and
              // pushes the amount to the end edge (a Flexible here would take a
              // flex share and leave the amount floating mid-row). It follows the
              // language's direction: formatMoney isolates its own number.
              // Capped width so it can still ellipsize at very large text.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  trailingText!,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.body.copyWith(color: secondary),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ],
            if (onTap != null && showChevron) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              // This icon mirrors itself in Arabic.
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: secondary,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return Semantics(label: semanticLabel, child: row);
    }
    return Semantics(
      button: true,
      label: semanticLabel ?? title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

/// A hairline divider between rows in a grouped list. It is inset on BOTH
/// edges so it never runs to a card edge, and the insets are reading-direction
/// aware (so a leading-aligned inset stays on the start side in RTL). Use this
/// instead of a bare `Divider(indent: …)`, which touches the opposite edge.
class RqRowDivider extends StatelessWidget {
  const RqRowDivider({
    this.startInset = AppSpacing.lg,
    this.endInset = AppSpacing.lg,
    super.key,
  });

  /// Inset on the reading-start side (e.g. aligned under a row's text when the
  /// row has a leading avatar — pass the avatar width + gap).
  final double startInset;

  /// Inset on the reading-end side. Keep it non-zero so the line never touches
  /// the card edge.
  final double endInset;

  @override
  Widget build(BuildContext context) {
    // Divider's indent already follows the reading direction.
    return Divider(
      height: 1,
      thickness: 1,
      indent: startInset,
      endIndent: endInset,
    );
  }
}
