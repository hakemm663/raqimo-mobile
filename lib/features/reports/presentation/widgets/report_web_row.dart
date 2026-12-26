import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

/// A quiet row at the bottom of the Reports page. Tapping it opens the web
/// app's reports page so the owner can get the full export / deeper view.
class ReportWebRow extends StatelessWidget {
  const ReportWebRow({super.key});

  static final Uri _reportUrl =
      Uri.parse('https://app.raqmio.com/app/reports');

  Future<void> _open() async {
    if (await canLaunchUrl(_reportUrl)) {
      await launchUrl(_reportUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return InkWell(
      onTap: _open,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            Icon(Icons.open_in_browser_outlined, size: 20, color: secondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l.reportsFullReportOnWeb,
                style: AppTextStyles.caption.copyWith(color: secondary),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: secondary),
          ],
        ),
      ),
    );
  }
}
