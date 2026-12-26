// Task entities for the Tasks feature (pure Dart — no Flutter imports).
// The list rows reuse WorkTask from the workspace feature; these add the
// richer shapes the detail page and the team workload strip need.

/// A light reference to another task (a subtask, a blocker, a related task).
class TaskLink {
  const TaskLink({required this.id, required this.title, required this.status});
  final String id;
  final String title;
  final String status;
  bool get isDone => status == 'done' || status == 'cancelled';
}

/// One task with everything the detail page shows. Null fields stay null
/// ("unknown"), never a made-up zero.
class TaskDetail {
  const TaskDetail({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    this.description,
    this.dueDate,
    this.startDate,
    this.projectId,
    this.projectName,
    this.assigneeId,
    this.estimateMinutes,
    this.tags = const <String>[],
    this.subtasks = const <TaskLink>[],
    this.blockedBy = const <TaskLink>[],
    this.blocking = const <TaskLink>[],
    this.related = const <TaskLink>[],
  });

  final String id;
  final String title;
  final String status;
  final String priority;
  final String? description;
  final DateTime? dueDate;
  final DateTime? startDate;
  final String? projectId;
  final String? projectName;
  final String? assigneeId;
  final int? estimateMinutes;
  final List<String> tags;
  final List<TaskLink> subtasks;
  final List<TaskLink> blockedBy;
  final List<TaskLink> blocking;
  final List<TaskLink> related;

  bool get isDone => status == 'done';
  bool get isClosed => status == 'done' || status == 'cancelled';

  /// Done subtasks over total; null when there are none.
  ({int done, int total})? get checklist => subtasks.isEmpty
      ? null
      : (done: subtasks.where((TaskLink s) => s.isDone).length, total: subtasks.length);
}

/// A project, for the filter chips and the create sheet picker.
class TaskProject {
  const TaskProject({required this.id, required this.name});
  final String id;
  final String name;
}

/// A task file attached by the team (opened by a short-lived signed URL).
class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.fileName,
    required this.contentType,
    required this.createdAt,
    this.sizeBytes,
  });
  final String id;
  final String fileName;
  final String contentType;
  final DateTime createdAt;
  final int? sizeBytes;
}

/// The team's load this week (GET /work/workload). Managers only.
class Workload {
  const Workload({required this.unassigned, required this.members});
  final int unassigned;
  final List<WorkloadMember> members;
}

class WorkloadMember {
  const WorkloadMember({
    required this.userId,
    required this.name,
    required this.active,
    required this.overdue,
    required this.dueThisWeek,
    required this.onLeaveToday,
    this.role,
    this.estimatedHoursThisWeek,
  });
  final String userId;
  final String name;
  final String? role;
  final int active;
  final int overdue;
  final int dueThisWeek;
  final bool onLeaveToday;
  final double? estimatedHoursThisWeek;
}
