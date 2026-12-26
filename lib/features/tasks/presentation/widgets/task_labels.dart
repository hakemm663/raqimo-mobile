import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/task_group.dart';

/// Human text for a raw task status; never shows the server's keyword.
String taskStatusText(AppLocalizations l, String s) => switch (s) {
      'backlog' => l.taskStatusBacklog,
      'todo' => l.taskStatusTodo,
      'in_progress' => l.taskStatusInProgress,
      'review' => l.taskStatusReview,
      'blocked' => l.taskStatusBlocked,
      'done' => l.taskStatusDone,
      'cancelled' => l.taskStatusCancelled,
      _ => s,
    };

String taskPriorityText(AppLocalizations l, String p) => switch (p) {
      'none' => l.taskPriorityNone,
      'low' => l.taskPriorityLow,
      'medium' => l.taskPriorityMedium,
      'high' => l.taskPriorityHigh,
      'urgent' => l.taskPriorityUrgent,
      _ => p,
    };

String taskGroupText(AppLocalizations l, TaskGroup g) => switch (g) {
      TaskGroup.late => l.tasksGroupLate,
      TaskGroup.today => l.tasksGroupToday,
      TaskGroup.thisWeek => l.tasksGroupThisWeek,
      TaskGroup.later => l.tasksGroupLater,
      TaskGroup.noDate => l.tasksGroupNoDate,
      TaskGroup.done => l.tasksGroupDone,
    };

/// Colour follows meaning: green working/done, amber waiting/blocked, blue
/// normal, neutral for parked work. Red is reserved for deleting.
RqStatusTone taskStatusTone(String s) => switch (s) {
      'done' || 'in_progress' => RqStatusTone.positive,
      'review' || 'blocked' => RqStatusTone.warning,
      'todo' => RqStatusTone.info,
      _ => RqStatusTone.neutral,
    };

/// A dot that marks high/urgent work. Nothing shows for lower priorities, so it
/// only ever draws attention when there is a reason to.
class PriorityDot extends StatelessWidget {
  const PriorityDot(this.priority, {super.key});
  final String priority;

  @override
  Widget build(BuildContext context) {
    if (priority != 'high' && priority != 'urgent') return const SizedBox.shrink();
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(color: AppColors.warning, shape: BoxShape.circle),
    );
  }
}

/// Options for a priority picker, high-to-low.
const List<String> kTaskPriorities = <String>['urgent', 'high', 'medium', 'low', 'none'];

/// The statuses a person moves a task through, in order.
const List<String> kTaskStatuses = <String>['todo', 'in_progress', 'review', 'blocked', 'done'];

/// Progress text for a checklist of subtasks.
String checklistText(AppLocalizations l, ({int done, int total}) c) =>
    l.taskChecklistProgress(c.done, c.total);
