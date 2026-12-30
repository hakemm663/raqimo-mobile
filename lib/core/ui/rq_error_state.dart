import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'rq_button.dart';

/// Shown when a request failed. This is NOT the empty state — never show
/// "nothing here" for a failure. The [RqErrorState.offline] variant is used
/// when the failure is a lost connection. Both offer a retry when [onRetry] is
/// given. All copy is passed in.
class RqErrorState extends StatelessWidget {
  const RqErrorState({
    required this.title,
    this.message,
    this.retryLabel,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.offline = false,
    super.key,
  });

  /// Offline variant — a lost-connection icon and the offline accent.
  const RqErrorState.offline({
    required String title,
    String? message,
    String? retryLabel,
    VoidCallback? onRetry,
    Key? key,
  }) : this(
          title: title,
          message: message,
          retryLabel: retryLabel,
          onRetry: onRetry,
          icon: Icons.wifi_off_rounded,
          offline: true,
          key: key,
        );

  final String title;
  final String? message;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final IconData icon;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color primary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color accent = offline ? AppColors.warning : AppColors.negative;

    return Center(
      // With large text on a small phone it is taller than the page.
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: accent),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(color: primary),
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: secondary),
              ),
            ],
            if (retryLabel != null && onRetry != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              RqButton.secondary(
                label: retryLabel!,
                onPressed: onRetry,
                icon: Icons.refresh_rounded,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
