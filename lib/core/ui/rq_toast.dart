import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Tone of an [RqToast].
enum RqToastVariant { success, error, info, warning }

/// A transient message shown over the current screen via the [ScaffoldMessenger]
/// (so it respects the bottom inset and stacks correctly). A light haptic fires
/// on success. Copy is passed in.
abstract final class RqToast {
  static void show(
    BuildContext context,
    String message, {
    RqToastVariant variant = RqToastVariant.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color accent, IconData icon) = switch (variant) {
      RqToastVariant.success => (AppColors.positive, Icons.check_circle_rounded),
      RqToastVariant.error => (AppColors.negative, Icons.error_rounded),
      RqToastVariant.warning => (AppColors.warning, Icons.warning_amber_rounded),
      RqToastVariant.info => (AppColors.info, Icons.info_rounded),
    };
    if (variant == RqToastVariant.success) {
      HapticFeedback.lightImpact();
    }

    final Color surface =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface;
    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: surface,
          elevation: 0,
          duration: duration,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
            side: BorderSide(color: border),
          ),
          content: Row(
            children: <Widget>[
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.body.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
