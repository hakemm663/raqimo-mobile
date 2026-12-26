import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_entities.dart';
import 'attendance_text.dart';

/// Four equal buttons: one tap starts that break.
class BreakPicker extends StatelessWidget {
  const BreakPicker({required this.onPick, super.key});

  /// Null while an action runs.
  final ValueChanged<BreakKind>? onPick;

  static const List<BreakKind> _kinds = <BreakKind>[
    BreakKind.lunch,
    BreakKind.prayer,
    BreakKind.short,
    BreakKind.other,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius = BorderRadius.circular(AppRadius.md);
    return Row(children: <Widget>[
      for (final (int i, BreakKind k) in _kinds.indexed) ...<Widget>[
        if (i > 0) const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Material(
            color: AppColors.warning.withValues(alpha: dark ? .16 : .10),
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onPick == null ? null : () => onPick!(k),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
                child: Column(children: <Widget>[
                  Icon(breakIcon(k), size: 24, color: AppColors.warning),
                  const SizedBox(height: AppSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(breakText(l, k),
                        maxLines: 1, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}
