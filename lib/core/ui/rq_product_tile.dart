import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'rq_motion.dart';
import '../utils/money_formatter.dart';

/// A compact tappable product tile for the POS grid.
///
/// Designed so that at least 8 tiles fit on a standard phone in 2 columns
/// (portrait, ~390 × 844 pt). Keep vertical padding lean.
///
/// When [image] is absent a quiet grey placeholder is shown with the product's
/// first letter or a shopping-bag icon. When [stockLeft] is not null and
/// ≤ [stockLowThreshold] a "N left" label appears.
class RqProductTile extends StatefulWidget {
  const RqProductTile({
    required this.name,
    required this.unitPrice,
    required this.currency,
    this.unit,
    this.priceText,
    this.outOfStock = false,
    this.outOfStockLabel = 'Out of stock',
    this.stockLeft,
    this.stockLeftLabel,
    this.stockLowThreshold = 5,
    this.stockIsLow = true,
    this.image,
    this.imageUrl,
    this.onTap,
    super.key,
  });

  final String name;
  final double unitPrice;
  final String currency;

  /// Unit label shown after the price (e.g. "/ hr", "/ kg").
  final String? unit;

  /// Shown in place of [unitPrice], for a range of prices.
  final String? priceText;

  /// When true the tile shows the [outOfStockLabel] badge and ignores taps.
  final bool outOfStock;

  /// Copy for the out-of-stock badge — passed in so it can be localized.
  final String outOfStockLabel;

  /// Current stock count. When ≤ [stockLowThreshold] a "N left" badge shows.
  final int? stockLeft;

  /// Localized "N left" text — if null and stockLeft is set, falls back to
  /// "${stockLeft} left".
  final String? stockLeftLabel;

  /// Below or equal to this count the stock badge appears. Default 5.
  final int stockLowThreshold;

  /// Amber badge. False shows the stock as a plain fact.
  final bool stockIsLow;

  /// Optional product photo (explicit ImageProvider). Takes precedence over
  /// [imageUrl]. When both are null a letter placeholder is shown.
  final ImageProvider? image;

  /// Remote URL of the product photo. A [NetworkImage] is created from it
  /// unless [image] is already provided. Falls back to the initial placeholder.
  final String? imageUrl;

  final VoidCallback? onTap;

  @override
  State<RqProductTile> createState() => _RqProductTileState();
}

class _RqProductTileState extends State<RqProductTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color border =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final bool disabled = widget.outOfStock || widget.onTap == null;
    final double opacity = disabled ? 0.45 : (_pressed ? 0.75 : 1.0);

    final bool showStockBadge = !widget.outOfStock &&
        widget.stockLeft != null &&
        widget.stockLeft! <= widget.stockLowThreshold;

    final String stockLabel =
        widget.stockLeftLabel ?? '${widget.stockLeft} left';

    return Semantics(
      button: !disabled,
      label: widget.name,
      enabled: !disabled,
      child: GestureDetector(
        onTap: disabled ? null : widget.onTap,
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        child: AnimatedOpacity(
          opacity: opacity,
          duration: RqMotion.press,
          child: Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius:
                  const BorderRadius.all(Radius.circular(AppRadius.card)),
              border: Border.all(
                color: _pressed ? AppColors.pressBorder : border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image area — always present (shows placeholder when no photo).
                // It takes the height the text leaves, and carries the stock badge.
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.card),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        () {
                          final Widget placeholder =
                              _Placeholder(name: widget.name, isDark: isDark);
                          final ImageProvider? img =
                              widget.image ?? (widget.imageUrl != null
                                  ? ResizeImage(NetworkImage(widget.imageUrl!), width: 600)
                                  : null);
                          return img != null
                              ? Image(
                                  image: img,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => placeholder,
                                )
                              : placeholder;
                        }(),
                        if (widget.outOfStock || showStockBadge)
                          PositionedDirectional(
                            start: AppSpacing.sm,
                            bottom: AppSpacing.xs,
                            child: _Badge(
                              label: widget.outOfStock
                                  ? widget.outOfStockLabel
                                  : stockLabel,
                              color: widget.outOfStock
                                  ? AppColors.negative
                                  : widget.stockIsLow
                                      ? AppColors.warning
                                      : AppColors.brandTeal,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Text area.
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name.
                      Text(
                        widget.name,
                        style: AppTextStyles.caption
                            .copyWith(color: textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      // Price row.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              widget.priceText ?? formatMoney(widget.unitPrice,
                                  currencyCode: widget.currency),
                              style: AppTextStyles.caption.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.unit != null)
                            Text(
                              widget.unit!,
                              style: AppTextStyles.caption.copyWith(
                                color: textSecondary,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grey placeholder with the product's first letter.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.name, required this.isDark});

  final String name;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color bg = isDark
        ? AppColors.darkSurfaceAlt
        : AppColors.lightSurfaceAlt;
    final Color fg = isDark
        ? AppColors.darkTextTertiary
        : AppColors.lightTextSecondary.withValues(alpha: 0.6);

    final String initial =
        name.isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        // Solid: it lies on a photo.
        color: Color.alphaBlend(
            color.withValues(alpha: 0.14),
            Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkSurface
                : AppColors.lightSurface),
        borderRadius:
            const BorderRadius.all(Radius.circular(AppRadius.pill)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontSize: 10,
        ),
      ),
    );
  }
}
