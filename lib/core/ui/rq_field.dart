import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A labelled text field. The [controller] and optional [focusNode] are owned
/// by the caller (never created here), per the build-method discipline. Shows
/// an inline [errorText]. All copy ([label], [hint]) is passed in.
class RqField extends StatelessWidget {
  const RqField({
    required this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.inputFormatters,
    this.autofillHints,
    this.textDirection,
    this.style,
    this.readOnly = false,
    this.onTap,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// Forces the input direction — e.g. LTR for money so Arabic keeps the digits
  /// and currency in order.
  final TextDirection? textDirection;

  /// Overrides the input text style (e.g. tabular money figures).
  final TextStyle? style;

  /// When true the field is a tappable, non-editable control (used by Select /
  /// DatePicker to open a sheet/picker instead of the keyboard).
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color fill =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt;
    // A field needs a clearly visible edge against the near-page inset fill —
    // stronger than the soft card hairline.
    final Color border = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFF0B1220).withValues(alpha: 0.16);
    final BorderRadius radius = BorderRadius.circular(AppRadius.input);
    final bool hasError = errorText != null && errorText!.isNotEmpty;

    OutlineInputBorder outline(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c, width: w),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: AppTextStyles.caption.copyWith(color: secondary)),
          const SizedBox(height: AppSpacing.xs),
        ],
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          onTap: onTap,
          mouseCursor: readOnly ? SystemMouseCursors.click : null,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textDirection: textDirection,
          maxLines: obscureText ? 1 : maxLines,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          style: (style ?? AppTextStyles.body).copyWith(color: primary),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: fill,
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(color: secondary),
            errorText: hasError ? errorText : null,
            errorStyle: AppTextStyles.caption.copyWith(color: AppColors.negative),
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, size: 20, color: secondary),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            enabledBorder: outline(border),
            focusedBorder: outline(AppColors.brandBlue, 2),
            errorBorder: outline(AppColors.negative),
            focusedErrorBorder: outline(AppColors.negative, 2),
          ),
        ),
      ],
    );
  }
}
