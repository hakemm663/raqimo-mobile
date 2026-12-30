import '../../../core/api/backend_api_client.dart';
import '../../../core/api/signed_upload.dart';
import '../../workspace/data/hr_mapper.dart';
import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/entities/employee.dart';
import '../domain/entities/hr_file.dart';
import '../domain/entities/new_review.dart';
import 'employee_mapper.dart';

/// Manager-facing per-employee REST calls. Throws [BackendApiException];
/// the repository maps it to a Failure.
/// Paths confirmed in hr-people.controller.ts and hr.controller.ts.
class EmployeeRemoteDataSource {
  const EmployeeRemoteDataSource(this._c, {SignedUpload upload = signedUpload}) : _upload = upload;
  final BackendApiClient _c;
  final SignedUpload _upload;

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
  Future<List<HrDocument>> documents(String id) async => _list(await _c.get('/hr/employees/$id/documents'))
      .map((dynamic e) => hrDocumentFrom(e as Map<String, dynamic>))
      .toList();

  /// A place for the file, the file, then the document that points at it.
  Future<void> addDocument(String id, NewHrDocument d) async {
    final Map<String, dynamic> slot = await _c.post('/hr/documents/upload-url', body: <String, dynamic>{
      'employeeId': id,
      'contentType': d.file.contentType,
    }) as Map<String, dynamic>;
    final String path = slot['storagePath'] as String;
    await _upload(
      bucket: 'hr-documents',
      path: path,
      token: slot['token'] as String,
      bytes: d.file.bytes,
      contentType: d.file.contentType,
    );
    await _c.post('/hr/employees/$id/documents', body: <String, dynamic>{
      'title': d.title.trim(),
      'category': d.category,
      'storagePath': path,
      if (d.expiresOn case final DateTime day) 'expiresOn': _day(day),
    });
  }

  /// GET /hr/reviews?employeeId=:id, newest first.
  Future<List<HrReview>> reviews(String employeeId) async =>
      _list(await _c.get('/hr/reviews', query: <String, String?>{'employeeId': employeeId}))
          .map((dynamic e) => hrReviewFrom(e as Map<String, dynamic>))
          .toList();

  /// POST /hr/reviews
  Future<void> addReview(String employeeId, NewReview r) async => _c.post('/hr/reviews', body: <String, dynamic>{
        'employeeId': employeeId,
        'period': r.period.trim(),
        'rating': r.rating,
        if (r.strengths.trim().isNotEmpty) 'strengths': r.strengths.trim(),
        if (r.improvements.trim().isNotEmpty) 'improvements': r.improvements.trim(),
      });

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
