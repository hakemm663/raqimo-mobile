import '../../../core/api/backend_api_client.dart';
import '../../../features/workspace/domain/entities/workspace_entities.dart'
    show WorkTask;
import '../domain/entities/task_move.dart';

/// REST calls for POST /work/tasks/{id}/move.
/// Verified in openapi.json: requires { status (enum), index (number 0-100000) }.
/// Note: SetTaskStatus (workspace) uses PATCH /work/tasks/{id} with {status} only;
/// that is correct for status-only transitions. This endpoint is for board card positioning.
class TaskMoveRemoteDataSource {
  const TaskMoveRemoteDataSource(this._c);
  final BackendApiClient _c;

  static WorkTask _task(Map<String, dynamic> t) => WorkTask(
        id: t['id'] as String,
        title: t['title'] as String? ?? '',
        status: t['status'] as String? ?? 'todo',
        priority: t['priority'] as String? ?? 'medium',
        dueDate: t['due_date'] is String
            ? DateTime.tryParse(t['due_date'] as String)?.toLocal()
            : null,
        projectName:
            (t['project'] as Map<String, dynamic>?)?['name'] as String?,
        assigneeId: t['assignee_user_id'] as String?,
      );

  Future<WorkTask> move(TaskMoveParams p) async => _task(
        await _c.post('/work/tasks/${p.id}/move', body: <String, dynamic>{
              'status': p.status,
              'index': p.index,
            }) as Map<String, dynamic>,
      );
}
