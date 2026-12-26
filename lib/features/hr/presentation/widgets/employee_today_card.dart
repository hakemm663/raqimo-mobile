import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../attendance/domain/entities/attendance_day.dart';
import '../../../attendance/presentation/widgets/attendance_text.dart';
import '../../../attendance/presentation/widgets/week_hours_card.dart';
import '../../domain/entities/employee.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// Today's state (working, on a break, not in, done) with time in, worked and
/// breaks — all from the server's attendance row for today.
class EmployeeTodayCard extends StatelessWidget {
  const EmployeeTodayCard({required this.attendance, super.key});
  final Section<List<EmployeeDay>> attendance;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = employeeSoft(context);
    final Widget inner = switch (attendance) {
      SectionIdle<List<EmployeeDay>>() ||
      SectionLoading<List<EmployeeDay>>() =>
        const RqSkeleton(height: 48, radius: AppRadius.md),
      SectionFailed<List<EmployeeDay>>() => Text(l.empUnknown, style: AppTextStyles.body.copyWith(color: soft)),
      SectionReady<List<EmployeeDay>>(:final List<EmployeeDay> value) => _content(context, l, value),
    };
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.empToday, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.md),
        inner,
      ]),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l, List<EmployeeDay> days) {
    final DateTime now = DateTime.now();
    final EmployeeDay? today = days
        .where((EmployeeDay d) => d.date.year == now.year && d.date.month == now.month && d.date.day == now.day)
        .firstOrNull;
    final EmployeeTodayState state = todayStateOf(today, now);
    final (String label, RqStatusTone tone) = switch (state) {
      EmployeeTodayState.working => (l.attWorking, RqStatusTone.positive),
      EmployeeTodayState.onBreak => (l.attOnBreak, RqStatusTone.warning),
      EmployeeTodayState.done => (l.empTodayDone, RqStatusTone.positive),
      EmployeeTodayState.notIn => (l.empTodayNotIn, RqStatusTone.neutral),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Align(alignment: AlignmentDirectional.centerStart, child: RqStatusBadge(label: label, tone: tone)),
      if (today != null && state != EmployeeTodayState.notIn) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Row(children: <Widget>[
          if (today.clockIn != null)
            Expanded(
                child:
                    EmployeeMetric(label: l.empTimeIn, value: formatTime(today.clockIn!), color: AppColors.brandBlue)),
          Expanded(
              child: EmployeeMetric(
                  label: l.attWorked,
                  value: durationText(l, Duration(minutes: today.workedMinutes)),
                  color: AppColors.positive)),
          Expanded(
              child: EmployeeMetric(
                  label: l.attendanceBreaksTitle,
                  value: durationText(l, Duration(minutes: today.breakMinutes)),
                  color: AppColors.warning)),
        ]),
      ],
    ]);
  }
}

/// The last seven days, from the same attendance fetch; hidden until it is ready.
class EmployeeWeekCard extends StatelessWidget {
  const EmployeeWeekCard({required this.attendance, super.key});
  final Section<List<EmployeeDay>> attendance;

  @override
  Widget build(BuildContext context) {
    if (attendance case SectionReady<List<EmployeeDay>>(:final List<EmployeeDay> value) when value.isNotEmpty) {
      final DateTime now = DateTime.now();
      final List<AttendanceDay> week = lastSevenDays(
        value
            .map((EmployeeDay d) =>
                AttendanceDay(date: d.date, workedMinutes: d.workedMinutes, missingClockOut: d.missingClockOut))
            .toList(),
        DateTime(now.year, now.month, now.day),
      );
      return WeekHoursCard(days: week);
    }
    return const SizedBox.shrink();
  }
}
