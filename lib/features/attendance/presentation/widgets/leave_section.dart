import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';

class LeaveSection extends StatelessWidget {
  const LeaveSection({required this.leave, required this.manager, required this.busy, super.key});
  final List<LeaveRequest> leave;
  final bool manager;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            Text(l.attendanceLeaveTitle, style: AppTextStyles.title),
            RqButton.secondary(
              label: l.attendanceRequestLeave,
              icon: Icons.add_rounded,
              expand: false,
              size: RqButtonSize.small,
              onPressed: busy ? null : () => _request(context, l),
            ),
          ]),
      const SizedBox(height: AppSpacing.md),
      if (leave.isEmpty)
        Text(l.attendanceLeaveNone, style: AppTextStyles.body.copyWith(color: _soft(context)))
      else
        for (final LeaveRequest r in leave)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _LeaveCard(request: r, manager: manager, busy: busy),
          ),
    ]);
  }

  Future<void> _request(BuildContext context, AppLocalizations l) async {
    final AttendanceCubit cubit = context.read<AttendanceCubit>();
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (range == null || !context.mounted) return;
    final String? kind = await RqSheet.show<String>(
      context: context,
      title: l.attendanceLeaveTitle,
      builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        for (final String k in const <String>['annual', 'sick', 'unpaid', 'other'])
          RqListRow(title: _kind(l, k), onTap: () => Navigator.pop(ctx, k)),
      ]),
    );
    if (kind == null || !context.mounted) return;
    final bool ok = await cubit.requestLeave(kind, range.start, range.end, null);
    if (ok && context.mounted) AppSnackbar.success(context, l.attendanceLeaveSent);
  }
}

Color _soft(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

String _kind(AppLocalizations l, String k) => switch (k) {
      'annual' => l.attLeaveAnnual,
      'sick' => l.attLeaveSick,
      'unpaid' => l.attLeaveUnpaid,
      _ => l.attLeaveOther,
    };

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.request, required this.manager, required this.busy});
  final LeaveRequest request;
  final bool manager;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AttendanceCubit cubit = context.read<AttendanceCubit>();
    final LeaveRequest r = request;
    final bool pending = r.status == 'pending';
    final String dates = r.days == 1 ? formatDate(r.start) : '${formatDayMonth(r.start)} – ${formatDate(r.end)}';
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(manager && r.employeeName != null ? r.employeeName! : _kind(l, r.kind),
                  style: AppTextStyles.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Text(
                <String>[
                  if (manager && r.employeeName != null) _kind(l, r.kind),
                  dates,
                  l.attDays(r.days),
                ].join(' · '),
                style: AppTextStyles.caption.copyWith(color: _soft(context)),
              ),
              if (r.reason case final String reason when reason.isNotEmpty)
                Text(reason, style: AppTextStyles.caption.copyWith(color: _soft(context))),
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
        if (pending && manager) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Row(children: <Widget>[
            Expanded(
              child: RqButton.secondary(
                  label: l.attendanceApprove,
                  icon: Icons.check_rounded,
                  onPressed: busy ? null : () => cubit.decide(r.id, true)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child:
                  RqButton.ghost(label: l.attendanceReject, onPressed: busy ? null : () => cubit.decide(r.id, false)),
            ),
          ]),
        ] else if (pending) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RqButton.ghost(
                label: l.attendanceCancelRequest, expand: false, onPressed: busy ? null : () => cubit.cancel(r.id)),
          ),
        ],
      ]),
    );
  }
}
