import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_message.dart';

/// Shows the agent's multi-step plan. Steps tick as each one completes.
class PlanCard extends StatelessWidget {
  const PlanCard({
    required this.plan,
    required this.steps,
    super.key,
  });

  final AgentPlan plan;
  final List<AgentStep> steps;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.brandBlue.withValues(alpha: 0.08)
            : AppColors.brandBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.brandBlue.withValues(alpha: dark ? 0.25 : 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            const Icon(Icons.format_list_numbered_outlined, size: 15, color: AppColors.brandBlue),
            const SizedBox(width: 6),
            Text(l.aiPlanTitle,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: AppColors.brandBlue, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 8),
          ...plan.steps.map((AgentPlanStep ps) {
            final AgentStepStatus status = _statusFor(ps.tool);
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _StepIcon(status: status, n: ps.n),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ps.text,
                      style: theme.textTheme.bodySmall?.copyWith(
                        decoration: status == AgentStepStatus.done
                            ? TextDecoration.lineThrough
                            : null,
                        color: status == AgentStepStatus.done
                            ? theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  AgentStepStatus _statusFor(String? tool) {
    if (tool == null) return AgentStepStatus.prepared;
    // Map by tool name or index order.
    final int idx = plan.steps.indexWhere((AgentPlanStep p) => p.tool == tool);
    if (idx == -1) return AgentStepStatus.prepared;
    if (idx < steps.length) return steps[idx].status;
    return AgentStepStatus.prepared;
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.status, required this.n});
  final AgentStepStatus status;
  final int n;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      AgentStepStatus.done => const Icon(Icons.check_circle, size: 16, color: AppColors.brandTeal),
      AgentStepStatus.error => const Icon(Icons.error_outline, size: 16, color: AppColors.warning),
      AgentStepStatus.running => const SizedBox(
          width: 16, height: 16,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.brandBlue)),
      AgentStepStatus.prepared => Container(
          width: 16, height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.4)),
          ),
          child: Center(
            child: Text('$n',
                style: const TextStyle(fontSize: 9, color: AppColors.brandBlue,
                    fontWeight: FontWeight.w700)),
          ),
        ),
    };
  }
}
