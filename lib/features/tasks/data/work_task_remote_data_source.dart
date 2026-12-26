import '../../../core/api/backend_api_client.dart';
import '../../workspace/domain/entities/workspace_entities.dart' show WorkTask;
import '../domain/entities/task.dart';

/// REST calls for the Tasks screens:
///  GET  /work/tasks            — list (assignee=me for Mine, due=all)
///  GET  /work/tasks/{id}       — one task with subtasks + dependencies
///  POST /work/tasks            — create (title, description, priority, project, assignee, due)
///  PATCH /work/tasks/{id}      — update any field
///  DELETE /work/tasks/{id}     — delete (managers)
///  GET  /work/projects         — projects, for the filter and the picker
///  GET  /work/workload         — team load this week (managers)
///  GET  /work/tasks/{id}/attachments + /work/attachments/{id}/url
/// Throws [BackendApiException]; the repository maps it to a Failure.
class WorkTaskRemoteDataSource {
  const WorkTaskRemoteDataSource(this._c);
  final BackendApiClient _c;

  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);
  static DateTime? _date(dynamic v) =>
      v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;
  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  WorkTask _row(Map<String, dynamic> t) => WorkTask(
        id: t['id'] as String,
        title: t['title'] as String? ?? '',
        status: t['status'] as String? ?? 'todo',
        priority: t['priority'] as String? ?? 'medium',
        dueDate: _date(t['due_date']),
        projectName: (t['project'] as Map<String, dynamic>?)?['name'] as String?,
        assigneeId: t['assignee_user_id'] as String?,
      );

  TaskLink _link(Map<String, dynamic> t) => TaskLink(
        id: t['id'] as String,
        title: t['title'] as String? ?? '',
        status: t['status'] as String? ?? 'todo',
      );

  List<TaskLink> _links(dynamic v) => (v as List<dynamic>? ?? const <dynamic>[])
      .map((dynamic e) => _link(e as Map<String, dynamic>))
      .toList();

  TaskDetail _detail(Map<String, dynamic> t) => TaskDetail(
        id: t['id'] as String,
        title: t['title'] as String? ?? '',
        status: t['status'] as String? ?? 'todo',
        priority: t['priority'] as String? ?? 'medium',
        description: (t['description'] as String?)?.trim().isNotEmpty ?? false
            ? (t['description'] as String).trim()
            : null,
        dueDate: _date(t['due_date']),
        startDate: _date(t['start_date']),
        projectId: t['project_id'] as String?,
        projectName: (t['project'] as Map<String, dynamic>?)?['name'] as String?,
        assigneeId: t['assignee_user_id'] as String?,
        estimateMinutes: (t['estimate_minutes'] as num?)?.toInt(),
        tags: (t['tags'] as List<dynamic>? ?? const <dynamic>[])
            .map((dynamic e) => e as String)
            .toList(),
        subtasks: _links(t['subtasks']),
        blockedBy: _links(t['blocked_by']),
        blocking: _links(t['blocking']),
        related: _links(t['related']),
      );

  Future<List<WorkTask>> tasks({required bool mine}) async =>
      (await _c.getAll('/work/tasks', query: <String, String?>{
        'assignee': mine ? 'me' : null,
        'due': 'all',
        'parentTaskId': 'top',
      })).map((dynamic e) => _row(e as Map<String, dynamic>)).toList();

  Future<List<TaskProject>> projects() async =>
      _list(await _c.get('/work/projects', query: const <String, String?>{'limit': '100'}))
          .map((dynamic e) {
        final Map<String, dynamic> p = e as Map<String, dynamic>;
        return TaskProject(id: p['id'] as String, name: p['name'] as String? ?? '');
      }).toList();

  Future<Workload> workload() async {
    final Map<String, dynamic> j = await _c.get('/work/workload') as Map<String, dynamic>;
    return Workload(
      unassigned: (j['unassigned'] as num?)?.toInt() ?? 0,
      members: (j['members'] as List<dynamic>? ?? const <dynamic>[]).map((dynamic e) {
        final Map<String, dynamic> m = e as Map<String, dynamic>;
        return WorkloadMember(
          userId: m['userId'] as String? ?? '',
          name: (m['name'] as String?)?.trim().isNotEmpty ?? false ? (m['name'] as String).trim() : '',
          role: m['role'] as String?,
          active: (m['active'] as num?)?.toInt() ?? 0,
          overdue: (m['overdue'] as num?)?.toInt() ?? 0,
          dueThisWeek: (m['dueThisWeek'] as num?)?.toInt() ?? 0,
          onLeaveToday: m['onLeaveToday'] == true,
          estimatedHoursThisWeek: (m['estimatedHoursThisWeek'] as num?)?.toDouble(),
        );
      }).toList(),
    );
  }

  Future<TaskDetail> task(String id) async =>
      _detail(await _c.get('/work/tasks/$id') as Map<String, dynamic>);

  Future<TaskDetail> create({
    required String title,
    String? description,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  }) async =>
      _detail(await _c.post('/work/tasks', body: <String, dynamic>{
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        if (priority != null) 'priority': priority,
        if (projectId != null) 'projectId': projectId,
        if (assigneeUserId != null) 'assigneeUserId': assigneeUserId,
        if (dueDate != null) 'dueDate': _ymd(dueDate),
      }) as Map<String, dynamic>);

  Future<TaskDetail> update(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  }) async =>
      _detail(await _c.patch('/work/tasks/$id', body: <String, dynamic>{
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (status != null) 'status': status,
        if (priority != null) 'priority': priority,
        if (projectId != null) 'projectId': projectId,
        if (assigneeUserId != null) 'assigneeUserId': assigneeUserId,
        if (dueDate != null) 'dueDate': _ymd(dueDate),
      }) as Map<String, dynamic>);

  Future<void> remove(String id) => _c.delete('/work/tasks/$id');

  Future<List<TaskAttachment>> attachments(String taskId) async =>
      _list(await _c.get('/work/tasks/$taskId/attachments')).map((dynamic e) {
        final Map<String, dynamic> a = e as Map<String, dynamic>;
        return TaskAttachment(
          id: a['id'] as String,
          fileName: a['file_name'] as String? ?? '',
          contentType: a['content_type'] as String? ?? '',
          sizeBytes: (a['size_bytes'] as num?)?.toInt(),
          createdAt: _date(a['created_at']) ?? DateTime.now(),
        );
      }).toList();

  Future<String> attachmentUrl(String id) async =>
      (await _c.get('/work/attachments/$id/url') as Map<String, dynamic>)['signedUrl'] as String;
}
