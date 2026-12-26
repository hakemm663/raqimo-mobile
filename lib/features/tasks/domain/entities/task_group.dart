// Grouping tasks for the list — a pure domain function (no Flutter imports),
// so it can be tested around midnight and week boundaries.

import '../../../workspace/domain/entities/workspace_entities.dart' show WorkTask;

/// The ordered buckets the list shows. [done] is collapsed by default in the UI.
enum TaskGroup { late, today, thisWeek, later, noDate, done }

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Start of the business week (Saturday), matching the server's
/// `d - ((dow + 1) % 7)`. Pure date arithmetic.
DateTime weekStartFor(DateTime now) {
  final DateTime today = _dateOnly(now);
  final int dow = today.weekday % 7; // Dart: Mon=1..Sun=7; Sun→0
  return today.subtract(Duration(days: (dow + 1) % 7));
}

/// Which bucket a task belongs to, given [now]. Closed tasks (done or
/// cancelled) are always [TaskGroup.done]; open tasks are placed by due date.
TaskGroup groupOf(WorkTask task, DateTime now) {
  if (task.status == 'done' || task.status == 'cancelled') return TaskGroup.done;
  final DateTime? due = task.dueDate;
  if (due == null) return TaskGroup.noDate;
  final DateTime today = _dateOnly(now);
  final DateTime d = _dateOnly(due);
  if (d.isBefore(today)) return TaskGroup.late;
  if (d.isAtSameMomentAs(today)) return TaskGroup.today;
  final DateTime weekEnd = weekStartFor(now).add(const Duration(days: 6));
  if (!d.isAfter(weekEnd)) return TaskGroup.thisWeek;
  return TaskGroup.later;
}

/// Groups [tasks] into the fixed order of [TaskGroup], keeping only non-empty
/// buckets. Inside a bucket, open tasks come first, then by due date (no date
/// last), so the next thing to do sits at the top of each group.
Map<TaskGroup, List<WorkTask>> groupTasks(List<WorkTask> tasks, DateTime now) {
  final Map<TaskGroup, List<WorkTask>> out = <TaskGroup, List<WorkTask>>{};
  for (final WorkTask t in tasks) {
    (out[groupOf(t, now)] ??= <WorkTask>[]).add(t);
  }
  for (final List<WorkTask> list in out.values) {
    list.sort((WorkTask a, WorkTask b) {
      final DateTime ad = a.dueDate ?? DateTime(9999);
      final DateTime bd = b.dueDate ?? DateTime(9999);
      return ad.compareTo(bd);
    });
  }
  return <TaskGroup, List<WorkTask>>{
    for (final TaskGroup g in TaskGroup.values)
      if (out[g] != null) g: out[g]!,
  };
}
