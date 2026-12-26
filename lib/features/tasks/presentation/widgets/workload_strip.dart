import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/task.dart';

/// The team's load this week — the one idea of the Team view: who is carrying
/// the most open work, who is late, and who is on leave. Real data from
/// GET /work/workload; no figure is invented.
class WorkloadStrip extends StatelessWidget {
  const WorkloadStrip({required this.workload, super.key});
  final Workload workload;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<WorkloadMember> members = workload.members.where((WorkloadMember m) => m.name.isNotEmpty).toList();
    if (members.isEmpty) return const SizedBox.shrink();
    return RqCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Text(l.tasksWorkloadTitle, style: AppTextStyles.bodyStrong.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (workload.unassigned > 0)
              RqBadge(label: l.tasksUnassignedCount(workload.unassigned), variant: RqBadgeVariant.warning),
          ]),
          const SizedBox(height: AppSpacing.md),
          // As tall as its text, so large fonts never clip.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: <Widget>[for (final WorkloadMember m in members) _MemberTile(member: m)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});
  final WorkloadMember member;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 132,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            RqAvatar(name: member.name, size: 28),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(isolateText(member.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text(l.tasksWorkloadOpen(member.active),
              style: AppTextStyles.caption.copyWith(color: AppColors.info.ink(context), fontWeight: FontWeight.w700)),
          if (member.onLeaveToday)
            Text(l.tasksOnLeave, style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context)))
          else if (member.overdue > 0)
            Text(l.tasksWorkloadLate(member.overdue),
                style:
                    AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
