import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_day.dart';
import 'attendance_text.dart';

/// Hours of the last seven days, from the server's records. No record, no bar.
class WeekHoursCard extends StatelessWidget {
  const WeekHoursCard({required this.days, super.key});
  final List<AttendanceDay> days;

  static const double _height = 84;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final int total = days.fold(0, (int s, AttendanceDay d) => s + d.workedMinutes);
    // A short day must not look like a full one: the scale is at least eight hours.
    final int top = days.fold(480, (int m, AttendanceDay d) => math.max(m, d.workedMinutes));
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Text(l.attWeek, style: AppTextStyles.bodyStrong),
              Text(durationText(l, Duration(minutes: total)),
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.brandBlue.ink(context))),
            ]),
        const SizedBox(height: AppSpacing.lg),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          for (final (int i, AttendanceDay d) in days.indexed) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                label: '${formatWeekday(d.date)} ${durationText(l, Duration(minutes: d.workedMinutes))}',
                child: ExcludeSemantics(
                  child: Column(children: <Widget>[
                    if (d.missingClockOut) const Icon(Icons.circle, size: 8, color: AppColors.warning),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      height: d.workedMinutes == 0 ? 4 : math.max(8, _height * d.workedMinutes / top),
                      decoration: BoxDecoration(
                        color: d.workedMinutes == 0
                            ? (dark ? AppColors.darkBorder : AppColors.lightBorder)
                            : AppColors.brandBlue.withValues(alpha: i == days.length - 1 ? 1 : .55),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(formatWeekdayShort(d.date),
                          maxLines: 1,
                          style: AppTextStyles.caption.copyWith(
                            color: i == days.length - 1 ? AppColors.brandBlue.ink(context) : soft,
                            fontWeight: i == days.length - 1 ? FontWeight.w700 : null,
                          )),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ]),
        if (days.any((AttendanceDay d) => d.missingClockOut)) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(l.attMissingOut, style: AppTextStyles.caption.copyWith(color: soft)),
        ],
      ]),
    );
  }
}
