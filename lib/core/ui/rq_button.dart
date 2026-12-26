import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'rq_motion.dart';

/// Visual weight of an [RqButton].
enum RqButtonVariant { primary, secondary, ghost, danger }

/// Height / padding preset of an [RqButton].
enum RqButtonSize { small, medium, large }

/// The design-system button. Model is shadcn/ui: one widget, variants and
/// sizes, a built-in loading state that also disables the button so an action
/// can never be triggered twice.
///
/// Copy is passed in via [label] / [semanticLabel]; nothing is hard-coded.
/// Supports RTL (icon follows text direction), large text (no fixed height
/// clipping — only a minimum), and a 48dp minimum touch target.
class RqButton extends StatelessWidget {
  const RqButton({
    required this.label,
    required this.onPressed,
    this.variant = RqButtonVariant.primary,
    this.size = RqButtonSize.medium,
    this.loading = false,
    this.icon,
    this.svg,
    this.expand = true,
    this.semanticLabel,
    super.key,
  });

  const RqButton.primary({
    required String label,
    required VoidCallback? onPressed,
    RqButtonSize size = RqButtonSize.medium,
    bool loading = false,
    IconData? icon,
    bool expand = true,
    String? semanticLabel,
    Key? key,
  }) : this(
          label: label,
          onPressed: onPressed,
          variant: RqButtonVariant.primary,
          size: size,
          loading: loading,
          icon: icon,
          expand: expand,
          semanticLabel: semanticLabel,
          key: key,
        );

  const RqButton.secondary({
    required String label,
    required VoidCallback? onPressed,
    RqButtonSize size = RqButtonSize.medium,
    bool loading = false,
    IconData? icon,
    String? svg,
    bool expand = true,
    String? semanticLabel,
    Key? key,
  }) : this(
          label: label,
          onPressed: onPressed,
          variant: RqButtonVariant.secondary,
          size: size,
          loading: loading,
          icon: icon,
          svg: svg,
          expand: expand,
          semanticLabel: semanticLabel,
          key: key,
        );

  const RqButton.ghost({
    required String label,
    required VoidCallback? onPressed,
    RqButtonSize size = RqButtonSize.medium,
    bool loading = false,
    IconData? icon,
    bool expand = false,
    String? semanticLabel,
    Key? key,
  }) : this(
          label: label,
          onPressed: onPressed,
          variant: RqButtonVariant.ghost,
          size: size,
          loading: loading,
          icon: icon,
          expand: expand,
          semanticLabel: semanticLabel,
          key: key,
        );

  const RqButton.danger({
    required String label,
    required VoidCallback? onPressed,
    RqButtonSize size = RqButtonSize.medium,
    bool loading = false,
    IconData? icon,
    bool expand = true,
    String? semanticLabel,
    Key? key,
  }) : this(
          label: label,
          onPressed: onPressed,
          variant: RqButtonVariant.danger,
          size: size,
          loading: loading,
          icon: icon,
          expand: expand,
          semanticLabel: semanticLabel,
          key: key,
        );

  final String label;
  final VoidCallback? onPressed;
  final RqButtonVariant variant;
  final RqButtonSize size;
  final bool loading;
  final IconData? icon;

  /// The logo of another app instead of an [icon].
  final String? svg;
  final bool expand;
  final String? semanticLabel;

  bool get _enabled => onPressed != null && !loading;

  double get _minHeight => switch (size) {
        RqButtonSize.small => 40,
        RqButtonSize.medium => 48,
        RqButtonSize.large => 56,
      };

  EdgeInsetsGeometry get _padding => switch (size) {
        RqButtonSize.small => const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        RqButtonSize.medium => const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        RqButtonSize.large => const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      };

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // A loading button keeps its active look (spinner on a filled surface); a
    // truly disabled button (onPressed == null) greys out with readable,
    // muted text in both themes — never white on a pale fill.
    final bool disabled = onPressed == null && !loading;
    final Color disabledFill = isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt;
    final Color disabledFg = isDark ? AppColors.darkTextTertiary : AppColors.lightTextSecondary;

    final Color fg = disabled
        ? disabledFg
        : switch (variant) {
            RqButtonVariant.primary || RqButtonVariant.danger => Colors.white,
            RqButtonVariant.secondary => isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            RqButtonVariant.ghost => AppColors.brand.ink(context),
          };

    final BorderRadius radius = BorderRadius.circular(AppRadius.input);
    final BoxDecoration decoration = disabled
        ? BoxDecoration(
            color: disabledFill,
            borderRadius: radius,
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          )
        : switch (variant) {
            // Darkened gradient so the WHITE label clears 4.5:1 over the whole
            // width (the vivid heroGradient does not: ~2.5:1 on its emerald).
            RqButtonVariant.primary => BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.heroCardGradient),
                borderRadius: radius,
              ),
            RqButtonVariant.danger => BoxDecoration(
                color: AppColors.negative,
                borderRadius: radius,
              ),
            RqButtonVariant.secondary => BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: radius,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            RqButtonVariant.ghost => BoxDecoration(borderRadius: radius),
          };

    final Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: _padding,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (loading) ...<Widget>[
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ] else if (icon != null || svg != null) ...<Widget>[
              svg == null ? Icon(icon, size: 18, color: fg) : SvgPicture.asset(svg!, width: 18, height: 18),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyStrong.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: semanticLabel ?? label,
      child: RqPressScale(
        enabled: _enabled,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _enabled ? onPressed : null,
            borderRadius: radius,
            // The label above already says it.
            child: ExcludeSemantics(child: Ink(decoration: decoration, child: content)),
          ),
        ),
      ),
    );
  }
}
