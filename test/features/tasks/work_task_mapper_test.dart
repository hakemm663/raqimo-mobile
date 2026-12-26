import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/tasks/data/work_task_remote_data_source.dart';
import 'package:raqimo/features/tasks/domain/entities/task.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

/// Overrides only the HTTP verbs; the Supabase-touching parent is never reached.
class _FakeClient extends BackendApiClient {
  _FakeClient(this.responses) : super(businessIdProvider: _emptyId);
  final Map<String, dynamic> responses;
  static String _emptyId() => '';
  String? lastPath;
  Map<String, String?>? lastQuery;

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    lastPath = path;
    lastQuery = query;
    return responses[path];
  }
}

void main() {
  test('tasks() maps snake_case rows and sends assignee=me, due=all, top', () async {
    final _FakeClient c = _FakeClient(<String, dynamic>{
      '/work/tasks': <dynamic>[
        <String, dynamic>{
          'id': 't1',
          'title': 'Pack orders',
          'status': 'in_progress',
          'priority': 'high',
          'due_date': '2026-12-26T00:00:00Z',
          'assignee_user_id': 'u9',
          'project': <String, dynamic>{'name': 'Launch'},
        },
      ],
    });
    final List<WorkTask> rows = await WorkTaskRemoteDataSource(c).tasks(mine: true);
    expect(rows.single.title, 'Pack orders');
    expect(rows.single.status, 'in_progress');
    expect(rows.single.projectName, 'Launch');
    expect(rows.single.assigneeId, 'u9');
    expect(c.lastQuery?['assignee'], 'me');
    expect(c.lastQuery?['due'], 'all');
    expect(c.lastQuery?['parentTaskId'], 'top');
  });

  test('task() maps description, dates and the subtask/dependency links', () async {
    final _FakeClient c = _FakeClient(<String, dynamic>{
      '/work/tasks/t1': <String, dynamic>{
        'id': 't1',
        'title': 'Ship v2',
        'status': 'todo',
        'priority': 'urgent',
        'description': '  Final checks  ',
        'due_date': '2026-12-30T00:00:00Z',
        'project_id': 'p1',
        'project': <String, dynamic>{'name': 'Launch'},
        'assignee_user_id': 'u1',
        'tags': <dynamic>['release'],
        'subtasks': <dynamic>[
          <String, dynamic>{'id': 's1', 'title': 'QA', 'status': 'done'},
          <String, dynamic>{'id': 's2', 'title': 'Docs', 'status': 'todo'},
        ],
        'blocked_by': <dynamic>[
          <String, dynamic>{'id': 'b1', 'title': 'API', 'status': 'in_progress'},
        ],
        'blocking': <dynamic>[],
        'related': <dynamic>[],
      },
    });
    final TaskDetail t = await WorkTaskRemoteDataSource(c).task('t1');
    expect(t.description, 'Final checks'); // trimmed
    expect(t.projectName, 'Launch');
    expect(t.tags, <String>['release']);
    expect(t.checklist, (done: 1, total: 2));
    expect(t.blockedBy.single.title, 'API');
    expect(t.dueDate!.year, 2026);
  });

  test('workload() maps members and the unassigned count', () async {
    final _FakeClient c = _FakeClient(<String, dynamic>{
      '/work/workload': <String, dynamic>{
        'unassigned': 3,
        'members': <dynamic>[
          <String, dynamic>{
            'userId': 'u1',
            'name': 'Mona',
            'active': 5,
            'overdue': 2,
            'dueThisWeek': 4,
            'onLeaveToday': false,
            'estimatedHoursThisWeek': 12.5,
          },
        ],
      },
    });
    final Workload w = await WorkTaskRemoteDataSource(c).workload();
    expect(w.unassigned, 3);
    expect(w.members.single.name, 'Mona');
    expect(w.members.single.active, 5);
    expect(w.members.single.overdue, 2);
    expect(w.members.single.estimatedHoursThisWeek, 12.5);
  });
}
