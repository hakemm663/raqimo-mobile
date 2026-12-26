import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_day.dart';
import 'attendance_text.dart';

/// "My working day": the totals, the breaks and what is on my list now.
class AttendanceDayDetails extends StatelessWidget {
  const AttendanceDayDetails({required this.day, super.key});
  final AttendanceToday day;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (day.clockIn != null) ...<Widget>[
        Text(l.attWorkingDay, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.md),
        LiveTick(
          running: day.state == ShiftState.onShift && !day.missingClockOut,
          every: const Duration(seconds: 20),
          builder: (BuildContext context, DateTime now) => _Totals(day: day, now: now),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (day.breaks.isNotEmpty) ...<Widget>[
        _Section(
            title: l.attendanceBreaksTitle,
            icon: Icons.coffee_outlined,
            color: AppColors.warning,
            children: <Widget>[
              for (final AttendanceBreak b in day.breaks)
                _Line(
                  label: breakText(l, b.kind),
                  value: '${formatTime(b.start)} – ${b.end == null ? l.attNow : formatTime(b.end!)}',
                  icon: breakIcon(b.kind),
                ),
            ]),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (day.tasks.isNotEmpty) ...<Widget>[
        _Section(
          title: '${l.empHomeMyTasks} (${day.tasksOpen})',
          icon: Icons.task_alt_rounded,
          color: AppColors.brandBlue,
          onTap: () => context.push('/tasks'),
          children: <Widget>[
            for (final AttendanceTask t in day.tasks)
              _Line(
                label: t.title,
                value: t.dueDate != null ? l.attDue(formatDayMonth(t.dueDate!)) : (t.inProgress ? l.attInProgress : ''),
                icon: t.inProgress ? Icons.play_circle_outline_rounded : Icons.radio_button_unchecked_rounded,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    ]);
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.day, required this.now});
  final AttendanceToday day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final int? active = day.activeMinutes;
    final Widget worked =
        RqStatCard(label: l.attWorked, value: durationText(l, day.workedAt(now)), icon: Icons.schedule_rounded);
    final Widget off = RqStatCard(
        label: l.attTimeOff,
        value: durationText(l, day.breaksAt(now)),
        icon: Icons.coffee_outlined,
        iconColor: AppColors.warning);
    final Widget done = RqStatCard(
        label: l.attTasksDone,
        value: formatNumber(day.tasksDone),
        icon: Icons.task_alt_rounded,
        iconColor: AppColors.positive);
    return Column(children: <Widget>[
      _pair(worked, off),
      const SizedBox(height: AppSpacing.sm),
      if (active == null)
        SizedBox(width: double.infinity, child: done)
      else
        _pair(
          RqStatCard(
              label: l.attActive,
              value: durationText(l, Duration(minutes: active)),
              icon: Icons.bolt_rounded,
              iconColor: AppColors.brandTeal),
          done,
        ),
    ]);
  }

  static Widget _pair(Widget a, Widget b) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Expanded(child: a),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: b),
        ]),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.color, required this.children, this.onTap});
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RqCard(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Row(children: <Widget>[
            RqIconTile(color: color, icon: icon, size: 36),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title, style: AppTextStyles.bodyStrong)),
            if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 24),
          ]),
          const SizedBox(height: AppSpacing.sm),
          ...children,
        ]),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Color soft =
        Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(children: <Widget>[
        Icon(icon, size: 20, color: soft),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.body)),
        const SizedBox(width: AppSpacing.sm),
        Text(value, style: AppTextStyles.caption.copyWith(color: soft)),
      ]),
    );
  }
}
