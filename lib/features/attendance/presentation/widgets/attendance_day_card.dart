import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/attendance_day.dart';
import 'attendance_text.dart';
import 'break_picker.dart';
import 'clock_in_flow.dart';
import 'day_line.dart';

/// Today: the live clock, the day drawn as a line, and the one thing to do next.
class AttendanceDayCard extends StatefulWidget {
  const AttendanceDayCard({required this.day, required this.busy, super.key});
  final AttendanceToday day;
  final bool busy;

  @override
  State<AttendanceDayCard> createState() => _AttendanceDayCardState();
}

class _AttendanceDayCardState extends State<AttendanceDayCard> {
  late bool _remote = widget.day.workMode == WorkMode.remote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AttendanceCubit cubit = context.read<AttendanceCubit>();
    final AttendanceToday day = widget.day;
    final AttendanceBreak? pause = day.currentBreak;
    final bool onShift = day.state == ShiftState.onShift;
    VoidCallback? idle(VoidCallback f) => widget.busy ? null : f;

    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Text(l.attMyDay, style: AppTextStyles.bodyStrong),
              RqStatusBadge(
                label: pause != null
                    ? l.attOnBreak
                    : switch (day.state) {
                        ShiftState.onShift => l.attWorking,
                        ShiftState.done => l.empHomeShiftDone,
                        ShiftState.notStarted => l.empHomeNotClockedIn,
                      },
                tone: pause != null
                    ? RqStatusTone.warning
                    : switch (day.state) {
                        ShiftState.onShift => RqStatusTone.positive,
                        ShiftState.done => RqStatusTone.info,
                        ShiftState.notStarted => RqStatusTone.neutral,
                      },
              ),
            ]),
        const SizedBox(height: AppSpacing.sm),
        if (day.clockIn != null)
          LiveTick(
            running: onShift && !day.missingClockOut,
            builder: (BuildContext context, DateTime now) => _Clock(day: day, now: now),
          )
        else
          _ShiftLine(day: day),
        const SizedBox(height: AppSpacing.lg),
        if (onShift) ...<Widget>[
          if (pause != null)
            RqButton.primary(
              label: l.empHomeEndBreak,
              icon: Icons.play_arrow_rounded,
              loading: widget.busy,
              onPressed: idle(cubit.endBreak),
            )
          else
            BreakPicker(onPick: widget.busy ? null : cubit.startBreak),
          const SizedBox(height: AppSpacing.sm),
          RqButton.secondary(
            label: l.empHomeClockOut,
            icon: Icons.logout_rounded,
            loading: widget.busy && pause == null,
            onPressed: idle(cubit.clockOut),
          ),
        ] else ...<Widget>[
          if (day.workMode == WorkMode.hybrid) ...<Widget>[
            RqSegmented(
              segments: <String>[l.attendanceOnSite, l.attendanceOffSite],
              index: _remote ? 1 : 0,
              onChanged: (int i) => setState(() => _remote = i == 1),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          RqButton.primary(
            label: day.state == ShiftState.done ? l.attClockInAgain : l.empHomeClockIn,
            icon: Icons.login_rounded,
            loading: widget.busy,
            onPressed: idle(() => clockInWithNotice(context, remote: _remote)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(_remote ? l.attendanceOffSiteNotice : l.attendanceLocationNotice, style: _soft(context)),
        ],
      ]),
    );
  }
}

TextStyle _soft(BuildContext context) => AppTextStyles.caption.copyWith(
    color:
        Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);

class _Clock extends StatelessWidget {
  const _Clock({required this.day, required this.now});
  final AttendanceToday day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AttendanceBreak? pause = day.currentBreak;
    final Duration worked = day.workedAt(now);
    final String place = day.remoteToday || day.onSite == false ? l.attendanceOffSite : l.attendanceOnSite;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(
        clockText(pause?.lengthAt(now) ?? worked),
        textDirection: TextDirection.ltr,
        style: AppTextStyles.metricValue.copyWith(
          fontSize: 44,
          height: 1.15,
          color: pause != null ? AppColors.warning.ink(context) : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        day.missingClockOut
            ? l.attMissingOutToday
            : pause != null
                ? l.attBreakWorked(breakText(l, pause.kind), durationText(l, worked))
                : <String>[
                    '${l.attendanceIn} ${formatTime(day.clockIn!)}',
                    if (day.clockOut != null) '${l.attendanceOut} ${formatTime(day.clockOut!)}',
                    place,
                  ].join(' · '),
        style: _soft(context),
      ),
      if (!day.missingClockOut) ...<Widget>[
        const SizedBox(height: AppSpacing.lg),
        DayLine(parts: day.partsAt(now)),
        const SizedBox(height: AppSpacing.xs),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
          Text(formatTime(day.clockIn!), style: _soft(context)),
          Text(day.clockOut == null ? l.attNow : formatTime(day.clockOut!), style: _soft(context)),
        ]),
      ],
    ]);
  }
}

/// Before clocking in: the shift that is planned, when there is one.
class _ShiftLine extends StatelessWidget {
  const _ShiftLine({required this.day});
  final AttendanceToday day;

  @override
  Widget build(BuildContext context) {
    final String? start = day.shiftStart;
    final String? end = day.shiftEnd;
    if (start == null || end == null) return const SizedBox.shrink();
    return Text('${day.shiftName ?? ''} · ${formatClock(start)} – ${formatClock(end)}', style: AppTextStyles.title);
  }
}
