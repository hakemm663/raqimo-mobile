import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A thin banner shown when the device is offline. This is a distinct state from
/// empty/error — it tells the user why writes are blocked and offers a retry.
/// Copy is passed in. Place it at the top of a screen (inside the safe area).
class RqOfflineBanner extends StatelessWidget {
  const RqOfflineBanner({
    required this.message,
    this.retryLabel,
    this.onRetry,
    super.key,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    const Color accent = AppColors.warning;
    return Semantics(
      liveRegion: true,
      label: message,
      child: Material(
        color: accent.withValues(alpha: 0.14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.wifi_off_rounded, size: 18, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.caption.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (retryLabel != null && onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    minimumSize: const Size(0, AppSpacing.minTouchTarget),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  ),
                  child: Text(retryLabel!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
