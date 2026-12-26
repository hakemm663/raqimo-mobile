// Project + calendar entities (pure Dart — no Flutter imports).

class WorkProject {
  const WorkProject({
    required this.id,
    required this.name,
    required this.status,
    this.description,
    this.deadline,
    this.taskCount = 0,
    this.doneCount = 0,
    this.clientName,
  });
  final String id;
  final String name;
  final String status; // active | completed | paused | cancelled
  final String? description;
  final DateTime? deadline;
  final int taskCount;
  final int doneCount;
  final String? clientName;

  bool get isActive => status == 'active';
  double get progress => taskCount == 0 ? 0 : doneCount / taskCount;
}

class WorkProjectMember {
  const WorkProjectMember({required this.userId, this.name, this.role});
  final String userId;
  final String? name;
  final String? role; // manager | member
}

class WorkMilestone {
  const WorkMilestone({
    required this.id,
    required this.title,
    required this.status,
    this.dueDate,
  });
  final String id;
  final String title;
  final DateTime? dueDate;
  final String status; // pending | done
}

class WorkProjectDetail extends WorkProject {
  const WorkProjectDetail({
    required super.id,
    required super.name,
    required super.status,
    super.description,
    super.deadline,
    super.taskCount,
    super.doneCount,
    super.clientName,
    required this.members,
    required this.milestones,
  });
  final List<WorkProjectMember> members;
  final List<WorkMilestone> milestones;
}

class CalendarEntry {
  const CalendarEntry({
    required this.id,
    required this.title,
    required this.type,
    required this.start,
    required this.status,
    this.end,
    this.projectName,
    this.assigneeId,
  });
  final String id;
  final String title;
  final String type; // task | leave | event | milestone
  final DateTime start;
  final DateTime? end;
  final String status;
  final String? projectName;
  final String? assigneeId;
}
