import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// Goals with their progress.
class EmployeeGoalsTab extends StatelessWidget {
  const EmployeeGoalsTab({required this.section, super.key});
  final Section<List<HrGoal>> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return employeeSectionBody<HrGoal>(
      context,
      section,
      emptyText: l.empNoGoals,
      retryTab: EmployeeTab.goals,
      isEmpty: (List<HrGoal> v) => v.isEmpty,
      content: (List<HrGoal> v) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final HrGoal g in v)
            Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: _Card(goal: g)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.goal});
  final HrGoal goal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = employeeSoft(context);
    final Color track = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final bool done = goal.status == 'done' || goal.progress >= 100;
    final Color fill = done ? AppColors.positive : AppColors.brandBlue;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          Expanded(child: Text(isolateText(goal.title), style: AppTextStyles.bodyStrong)),
          const SizedBox(width: AppSpacing.sm),
          if (done)
            RqStatusBadge(label: l.empGoalDone, tone: RqStatusTone.positive)
          else
            Text(formatPercent(goal.progress / 100), style: AppTextStyles.bodyStrong.copyWith(color: fill)),
        ]),
        if (goal.description case final String d when d.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Text(isolateText(d), style: AppTextStyles.caption.copyWith(color: soft)),
        ],
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: goal.progress.clamp(0, 100) / 100,
            minHeight: 8,
            backgroundColor: track,
            valueColor: AlwaysStoppedAnimation<Color>(fill),
          ),
        ),
        if (goal.dueDate != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(l.attDue(formatDate(goal.dueDate!)), style: AppTextStyles.caption.copyWith(color: soft)),
        ],
      ]),
    );
  }
}
