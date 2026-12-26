import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/reports_state.dart' show CardData, CardErr, CardOk;

/// One chart with its title. A part that failed says so and offers a retry;
/// [body] gives null when there is nothing to draw, and [empty] says why.
class ReportCard<T> extends StatelessWidget {
  const ReportCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.result,
    required this.empty,
    required this.onRetry,
    required this.body,
    this.note,
    super.key,
  });

  final String title;
  final IconData icon;
  final Color color;
  final CardData<T> result;
  final String empty;
  final VoidCallback onRetry;
  final Widget? Function(T data) body;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextStyle soft =
        AppTextStyles.caption.copyWith(color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          RqIconTile(icon: icon, color: color, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(title, style: AppTextStyles.bodyStrong),
              if (note != null) Text(note!, style: soft),
            ]),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        switch (result) {
          CardErr<T>() => Row(children: <Widget>[
              Expanded(
                  child: Text(l.reportsPartLoadError, style: soft.copyWith(color: AppColors.warning.ink(context)))),
              Flexible(child: TextButton(onPressed: onRetry, child: Text(l.retry))),
            ]),
          CardOk<T>(:final T data) => body(data) ?? Text(empty, style: soft),
        },
      ]),
    );
  }
}
