import '../../../core/api/backend_api_client.dart';
import '../domain/entities/project_entities.dart';

/// REST calls for /work/projects and /work/calendar.
/// Throws [BackendApiException]; the repository maps it.
class ProjectRemoteDataSource {
  const ProjectRemoteDataSource(this._c);
  final BackendApiClient _c;

  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);
  static DateTime? _date(dynamic v) =>
      v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;

  WorkProject _project(Map<String, dynamic> p) => WorkProject(
        id: p['id'] as String,
        name: p['name'] as String? ?? '',
        status: p['status'] as String? ?? 'active',
        description: p['description'] as String?,
        deadline: _date(p['deadline'] ?? p['endDate']),
        taskCount: (p['taskCount'] as num?)?.toInt() ?? 0,
        doneCount: (p['doneCount'] as num?)?.toInt() ?? 0,
        clientName: (p['client'] as Map<String, dynamic>?)?['name'] as String?,
      );

  Future<List<WorkProject>> projects({String? status}) async => _list(
        await _c.get('/work/projects',
            query: <String, String?>{if (status != null) 'status': status, 'limit': '100'}),
      ).map((e) => _project(e as Map<String, dynamic>)).toList();

  Future<WorkProjectDetail> projectDetail(String id) async {
    final Map<String, dynamic> p =
        await _c.get('/work/projects/$id') as Map<String, dynamic>;
    final List<dynamic> rawMembers =
        (p['members'] as List<dynamic>?) ?? const <dynamic>[];
    final List<dynamic> rawMilestones =
        _list(await _c.get('/work/projects/$id/milestones'));
    return WorkProjectDetail(
      id: p['id'] as String,
      name: p['name'] as String? ?? '',
      status: p['status'] as String? ?? 'active',
      description: p['description'] as String?,
      deadline: _date(p['deadline'] ?? p['endDate']),
      taskCount: (p['taskCount'] as num?)?.toInt() ?? 0,
      doneCount: (p['doneCount'] as num?)?.toInt() ?? 0,
      clientName: (p['client'] as Map<String, dynamic>?)?['name'] as String?,
      members: rawMembers.map((m) {
        final Map<String, dynamic> mm = m as Map<String, dynamic>;
        return WorkProjectMember(
          userId: (mm['userId'] ?? mm['id']) as String,
          name: mm['fullName'] as String?,
          role: mm['role'] as String?,
        );
      }).toList(),
      milestones: rawMilestones.map((m) {
        final Map<String, dynamic> ms = m as Map<String, dynamic>;
        return WorkMilestone(
          id: ms['id'] as String,
          title: ms['title'] as String? ?? '',
          status: ms['status'] as String? ?? 'pending',
          dueDate: _date(ms['dueDate']),
        );
      }).toList(),
    );
  }

  Future<List<CalendarEntry>> calendar({
    required DateTime from,
    required DateTime to,
    bool mine = false,
  }) async =>
      _list(await _c.get('/work/calendar', query: <String, String?>{
        'from': from.toIso8601String().substring(0, 10),
        'to': to.toIso8601String().substring(0, 10),
        if (mine) 'mine': 'true',
      }))
          .map((e) {
            final Map<String, dynamic> c = e as Map<String, dynamic>;
            return CalendarEntry(
              id: c['id'] as String,
              title: c['title'] as String? ?? '',
              type: c['type'] as String? ?? 'task',
              start: DateTime.parse(c['start'] as String).toLocal(),
              end: _date(c['end']),
              status: c['status'] as String? ?? 'open',
              projectName:
                  (c['project'] as Map<String, dynamic>?)?['name'] as String?,
              assigneeId: c['assigneeUserId'] as String?,
            );
          })
          .toList();
}
