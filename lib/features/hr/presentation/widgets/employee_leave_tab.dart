import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/employee.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// The person's leave requests, with balance on top and Approve/Decline on
/// pending ones for the manager.
class EmployeeLeaveTab extends StatelessWidget {
  const EmployeeLeaveTab({required this.employee, required this.section, required this.busy, super.key});
  final Employee employee;
  final Section<List<LeaveRequest>> section;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (employee.annualLeaveDays != null || employee.sickLeaveDays != null) ...<Widget>[
        _Balance(employee: employee),
        const SizedBox(height: AppSpacing.lg),
      ],
      employeeSectionBody<LeaveRequest>(
        context,
        section,
        emptyText: l.attendanceLeaveNone,
        retryTab: EmployeeTab.leave,
        isEmpty: (List<LeaveRequest> v) => v.isEmpty,
        content: (List<LeaveRequest> v) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final LeaveRequest r in v)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _Card(request: r, busy: busy),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.employee});
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String days(double v) => l.attDays(v == v.roundToDouble() ? v.toInt() : v.ceil());
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.empLeaveBalance, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.md),
        Row(children: <Widget>[
          if (employee.annualLeaveDays != null)
            Expanded(
                child: EmployeeMetric(
                    label: l.attLeaveAnnual, value: days(employee.annualLeaveDays!), color: AppColors.info)),
          if (employee.sickLeaveDays != null)
            Expanded(
                child:
                    EmployeeMetric(label: l.attLeaveSick, value: days(employee.sickLeaveDays!), color: AppColors.info)),
        ]),
      ]),
    );
  }
}

String _kind(AppLocalizations l, String k) => switch (k) {
      'annual' => l.attLeaveAnnual,
      'sick' => l.attLeaveSick,
      'unpaid' => l.attLeaveUnpaid,
      _ => l.attLeaveOther,
    };

class _Card extends StatelessWidget {
  const _Card({required this.request, required this.busy});
  final LeaveRequest request;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = employeeSoft(context);
    final EmployeeCubit cubit = context.read<EmployeeCubit>();
    final LeaveRequest r = request;
    final bool pending = r.status == 'pending';
    final String dates = r.days == 1 ? formatDate(r.start) : '${formatDayMonth(r.start)} – ${formatDate(r.end)}';
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(_kind(l, r.kind), style: AppTextStyles.bodyStrong),
              const SizedBox(height: AppSpacing.xxs),
              Text('$dates · ${l.attDays(r.days)}', style: AppTextStyles.caption.copyWith(color: soft)),
              if (r.reason case final String reason when reason.isNotEmpty)
                Text(isolateText(reason), style: AppTextStyles.caption.copyWith(color: soft)),
            ]),
          ),
          const SizedBox(width: AppSpacing.sm),
          RqStatusBadge(
            label: switch (r.status) {
              'approved' => l.attLeaveApproved,
              'rejected' => l.attLeaveRejected,
              'cancelled' => l.attLeaveCancelled,
              _ => l.attLeavePending,
            },
            tone: switch (r.status) {
              'approved' => RqStatusTone.positive,
              'pending' => RqStatusTone.warning,
              _ => RqStatusTone.neutral,
            },
          ),
        ]),
        if (pending) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Row(children: <Widget>[
            Expanded(
              child: RqButton.secondary(
                label: l.attendanceApprove,
                icon: Icons.check_rounded,
                onPressed: busy ? null : () => cubit.decideLeave(r.id, approve: true),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: RqButton.ghost(
                label: l.attendanceReject,
                onPressed: busy ? null : () => cubit.decideLeave(r.id, approve: false),
              ),
            ),
          ]),
        ],
      ]),
    );
  }
}
