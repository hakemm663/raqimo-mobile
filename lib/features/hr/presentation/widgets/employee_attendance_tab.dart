import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../attendance/presentation/widgets/attendance_text.dart';
import '../../domain/entities/employee.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// Past days with in/out, worked, breaks, and a "no clock-out" note.
class EmployeeAttendanceTab extends StatelessWidget {
  const EmployeeAttendanceTab({required this.section, super.key});
  final Section<List<EmployeeDay>> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return employeeSectionBody<EmployeeDay>(
      context,
      section,
      emptyText: l.empNoAttendance,
      retryTab: EmployeeTab.attendance,
      isEmpty: (List<EmployeeDay> v) => v.every((EmployeeDay d) => d.clockIn == null),
      content: (List<EmployeeDay> v) {
        final List<EmployeeDay> days = v.where((EmployeeDay d) => d.clockIn != null).toList();
        return RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final (int i, EmployeeDay d) in days.indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(),
              _Row(day: d),
            ],
          ]),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.day});
  final EmployeeDay day;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = employeeSoft(context);
    final String inOut = day.missingClockOut
        ? l.empNoClockOut
        : <String>[
            if (day.clockIn != null) '${l.attendanceIn} ${formatTime(day.clockIn!)}',
            if (day.clockOut != null) '${l.attendanceOut} ${formatTime(day.clockOut!)}',
          ].join('  ·  ');
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text('${formatWeekday(day.date)} · ${formatDayMonth(day.date)}', style: AppTextStyles.bodyStrong),
            const SizedBox(height: AppSpacing.xxs),
            Text(inOut,
                style:
                    AppTextStyles.caption.copyWith(color: day.missingClockOut ? AppColors.warning.ink(context) : soft)),
          ]),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          durationText(l, Duration(minutes: day.workedMinutes)),
          style: AppTextStyles.bodyStrong
              .copyWith(color: day.missingClockOut ? AppColors.warning.ink(context) : AppColors.positive.ink(context)),
        ),
      ]),
    );
  }
}
