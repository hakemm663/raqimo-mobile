import '../../../core/api/backend_api_client.dart';
import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/entities/employee.dart';
import 'employee_mapper.dart';

/// Manager-facing per-employee REST calls. Throws [BackendApiException];
/// the repository maps it to a Failure.
/// Paths confirmed in hr-people.controller.ts and hr.controller.ts.
class EmployeeRemoteDataSource {
  const EmployeeRemoteDataSource(this._c);
  final BackendApiClient _c;

  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);
  static DateTime? _date(dynamic v) => v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;
  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// GET /hr/employees/:id
  Future<Employee> employee(String id) async => employeeFrom(await _c.get('/hr/employees/$id') as Map<String, dynamic>);

  /// PATCH /hr/employees/:id → the fresh record.
  Future<Employee> update(String id, EmployeeFields fields) async =>
      employeeFrom(await _c.patch('/hr/employees/$id', body: employeeFieldsBody(fields)) as Map<String, dynamic>);

  /// POST /hr/employees/:id/archive → the fresh record.
  Future<Employee> archive(String id) async =>
      employeeFrom(await _c.post('/hr/employees/$id/archive', body: const <String, dynamic>{}) as Map<String, dynamic>);

  /// POST /hr/employees/:id/restore → the fresh record.
  Future<Employee> restore(String id) async =>
      employeeFrom(await _c.post('/hr/employees/$id/restore', body: const <String, dynamic>{}) as Map<String, dynamic>);

  /// GET /hr/attendance?userId&from&to — the person's recent days (newest first).
  Future<List<EmployeeDay>> attendance(String userId, DateTime from, DateTime to) async => _list(
        await _c.get('/hr/attendance', query: <String, String?>{
          'userId': userId,
          'from': _day(from),
          'to': _day(to),
          'limit': '60',
        }),
      ).map((dynamic e) => employeeDayFrom(e as Map<String, dynamic>)).toList();

  /// GET /hr/employees/:id/documents
  Future<List<HrDocument>> documents(String id) async =>
      _list(await _c.get('/hr/employees/$id/documents')).map((dynamic e) {
        final Map<String, dynamic> d = e as Map<String, dynamic>;
        return HrDocument(
          id: d['id'] as String,
          title: d['title'] as String? ?? '',
          category: d['category'] as String? ?? 'other',
          createdAt: _date(d['createdAt']) ?? DateTime.now(),
        );
      }).toList();

  /// GET /hr/goals?employeeId=:id
  Future<List<HrGoal>> goals(String employeeId) async =>
      _list(await _c.get('/hr/goals', query: <String, String?>{'employeeId': employeeId})).map((dynamic e) {
        final Map<String, dynamic> g = e as Map<String, dynamic>;
        return HrGoal(
          id: g['id'] as String,
          title: g['title'] as String? ?? '',
          description: g['description'] as String?,
          dueDate: _date(g['dueDate']),
          progress: (g['progress'] as num?)?.toInt() ?? 0,
          status: g['status'] as String? ?? 'active',
        );
      }).toList();

  /// GET /work/tasks?assigneeUserId=:userId&due=open — this person's open tasks.
  Future<List<WorkTask>> tasks(String userId) async => _list(await _c.get('/work/tasks', query: <String, String?>{
        'assigneeUserId': userId,
        'due': 'open',
        'limit': '100',
      }))
          .map((dynamic e) {
        final Map<String, dynamic> t = e as Map<String, dynamic>;
        return WorkTask(
          id: t['id'] as String,
          title: t['title'] as String? ?? '',
          status: t['status'] as String? ?? 'todo',
          priority: t['priority'] as String? ?? 'medium',
          dueDate: _date(t['due_date']),
          projectName: (t['project'] as Map<String, dynamic>?)?['name'] as String?,
          assigneeId: t['assignee_user_id'] as String?,
        );
      }).toList();
}
