import '../../../core/api/backend_api_client.dart';
import '../../attendance/data/attendance_day_mapper.dart';
import '../domain/entities/workspace_entities.dart';

/// REST calls to the Business OS endpoints + JSON → entity mapping.
/// Throws [BackendApiException]; the repository maps it to a Failure.
class WorkspaceRemoteDataSource {
  const WorkspaceRemoteDataSource(this._c, {String? Function()? userId}) : _userId = userId;
  final String? Function()? _userId;
  final BackendApiClient _c;

  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);
  static DateTime? _date(dynamic v) => v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;
  static double? _num(dynamic v) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

  Future<WorkspaceAccess> access() async {
    final Map<String, dynamic> j = await _c.get('/workspace/context') as Map<String, dynamic>;
    final List<dynamic> mods = j['modules'] as List<dynamic>? ?? const <dynamic>[];
    final Map<String, dynamic> me = j['me'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final Map<String, dynamic> biz = j['business'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return WorkspaceAccess(
      role: workRoleFrom(me['role'] as String?),
      displayName: me['displayName'] as String?,
      businessName: biz['name'] as String?,
      hasGeofence: biz['geofence'] != null,
      businessType: biz['type'] as String?,
      modules: mods.map((m) => (m as Map<String, dynamic>)['key'] as String).toSet(),
      writable: mods
          .where((m) => (m as Map<String, dynamic>)['canWrite'] == true)
          .map((m) => (m as Map<String, dynamic>)['key'] as String)
          .toSet(),
    );
  }

  Future<TodayCounters> today() async {
    final Map<String, dynamic> j = await _c.get('/workspace/today') as Map<String, dynamic>;
    return TodayCounters(<String, int>{
      for (final MapEntry<String, dynamic> e in j.entries)
        if (e.value is num) e.key: (e.value as num).toInt()
    });
  }

  WorkTask _task(Map<String, dynamic> t) => WorkTask(
        id: t['id'] as String,
        title: t['title'] as String? ?? '',
        status: t['status'] as String? ?? 'todo',
        priority: t['priority'] as String? ?? 'medium',
        dueDate: _date(t['due_date']),
        projectName: (t['project'] as Map<String, dynamic>?)?['name'] as String?,
        assigneeId: t['assignee_user_id'] as String?,
      );

  Future<List<WorkTask>> tasks({required bool mine, required String due}) async => _list(await _c
          .get('/work/tasks', query: <String, String?>{'assignee': mine ? 'me' : null, 'due': due, 'limit': '100'}))
      .map((e) => _task(e as Map<String, dynamic>))
      .toList();

  Future<WorkTask> createTask(String title, DateTime? due, String? assigneeId) async =>
      _task(await _c.post('/work/tasks', body: <String, dynamic>{
        'title': title,
        if (due != null) 'dueDate': due.toIso8601String().substring(0, 10),
        if (assigneeId != null) 'assigneeUserId': assigneeId,
      }) as Map<String, dynamic>);

  Future<WorkTask> setTaskStatus(String id, String status) async =>
      _task(await _c.patch('/work/tasks/$id', body: <String, dynamic>{'status': status}) as Map<String, dynamic>);

  Delivery _delivery(Map<String, dynamic> d) => Delivery(
        id: d['id'] as String,
        status: d['status'] as String? ?? 'pending',
        recipientName: d['recipient_name'] as String?,
        recipientPhone: d['recipient_phone'] as String?,
        address: d['address'] as String?,
        city: d['city'] as String?,
        destLat: _num(d['dest_lat']),
        destLng: _num(d['dest_lng']),
        orderNumber: (d['order'] as Map<String, dynamic>?)?['order_number'] as String?,
        failureReason: d['failure_reason'] as String?,
        trackingUrl: d['tracking_url'] as String?,
        courierId: d['courier_user_id'] as String?,
        etaMinutes: (d['eta_minutes'] as num?)?.toInt(),
        arrivedAt: _date(d['arrived_at']),
        lastLat: _num(d['last_lat']),
        lastLng: _num(d['last_lng']),
        courierSeenAt: _date(d['last_seen_at']),
        customerPinned: d['dest_source'] == 'customer',
        courierName: d['courier_name'] as String?,
        cashCollected: _num(d['cash_collected']),
      );

  Future<List<Delivery>> deliveries({required bool mine, required bool active}) async => _list(await _c.get(
          '/deliveries',
          query: <String, String?>{'courier': mine ? 'me' : null, 'state': active ? 'active' : 'done', 'limit': '100'}))
      .map((e) => _delivery(e as Map<String, dynamic>))
      .toList();

  Future<Delivery> progress(String id, String status, String? note, GeoPoint? at, {double? cash}) async =>
      _delivery(await _c.post('/deliveries/$id/progress', body: <String, dynamic>{
        'status': status,
        if (note != null && status == 'delivered') 'proofNote': note,
        if (note != null && status == 'failed') 'failureReason': note,
        if (cash != null && status == 'delivered') 'cashCollected': cash,
        if (at != null) 'lat': at.lat,
        if (at != null) 'lng': at.lng,
      }) as Map<String, dynamic>);

  Future<void> ping(String id, GeoPoint at) =>
      _c.post('/deliveries/$id/location', body: <String, dynamic>{'lat': at.lat, 'lng': at.lng});

  Future<Delivery> assign(String id, String? courierUserId) async => _delivery(
        await _c.post('/deliveries/$id/assign', body: <String, dynamic>{'courierUserId': courierUserId})
            as Map<String, dynamic>,
      );

  Future<AttendanceToday> attendanceToday() async =>
      attendanceTodayFrom(await _c.get('/hr/attendance/today') as Map<String, dynamic>);

  /// The signed-in person's own days. Managers would get the whole team without a user id,
  /// so without one there is nothing to show.
  Future<List<AttendanceDay>> myAttendance(DateTime from, DateTime to) async {
    final String? me = _userId?.call();
    if (me == null) return const <AttendanceDay>[];
    final dynamic rows = await _c.get('/hr/attendance', query: <String, String?>{
      'from': _day(from),
      'to': _day(to),
      'userId': me,
      'limit': '50',
    });
    return _list(rows).map((dynamic e) => attendanceDayFrom(e as Map<String, dynamic>)).toList();
  }

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> clockIn(GeoPoint? at, {bool? remote}) => _c.post('/hr/attendance/clock-in', body: <String, dynamic>{
        if (remote != null) 'mode': remote ? 'remote' : 'onsite',
        if (at != null) 'lat': at.lat,
        if (at != null) 'lng': at.lng,
      });
  Future<void> clockOut() => _c.post('/hr/attendance/clock-out', body: const <String, dynamic>{});

  Future<List<LeaveRequest>> leave({String? status}) async =>
      _list(await _c.get('/hr/leave', query: <String, String?>{'limit': '100', 'status': status})).map((e) {
        final Map<String, dynamic> l = e as Map<String, dynamic>;
        return LeaveRequest(
          id: l['id'] as String,
          userId: l['user_id'] as String,
          kind: l['kind'] as String? ?? 'other',
          start: DateTime.parse(l['start_date'] as String),
          end: DateTime.parse(l['end_date'] as String),
          status: l['status'] as String? ?? 'pending',
          reason: l['reason'] as String?,
          employeeName: (l['employee'] as Map<String, dynamic>?)?['fullName'] as String?,
        );
      }).toList();

  Future<void> requestLeave(String kind, DateTime start, DateTime end, String? reason) =>
      _c.post('/hr/leave', body: <String, dynamic>{
        'kind': kind,
        'startDate': start.toIso8601String().substring(0, 10),
        'endDate': end.toIso8601String().substring(0, 10),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      });

  Future<void> decideLeave(String id, bool approve) =>
      _c.post('/hr/leave/$id/decision', body: <String, dynamic>{'decision': approve ? 'approved' : 'rejected'});

  Future<void> cancelLeave(String id) => _c.post('/hr/leave/$id/cancel', body: const <String, dynamic>{});

  /// HR employee records (owner/admin see everyone; RLS).
  Future<List<TeamMember>> team() async => _list(await _c.get('/hr/employees')).map((e) {
        final Map<String, dynamic> m = e as Map<String, dynamic>;
        return TeamMember(
          userId: (m['userId'] ?? m['id']) as String,
          role: workRoleFrom(m['accessRole'] as String?),
          name: m['fullName'] as String?,
          email: m['email'] as String?,
          jobTitle: m['jobTitle'] as String?,
          employeeCode: m['employeeCode'] as String?,
          department: m['department'] as String?,
        );
      }).toList();

  /// Creates the login (credentials e-mailed by the server) and the HR record.
  Future<String> createEmployee(String name, String email, WorkRole role, String? jobTitle) async {
    final Map<String, dynamic> j = await _c.post('/hr/employees', body: <String, dynamic>{
      'fullName': name,
      'email': email,
      'accessRole': role.name,
      if (jobTitle != null && jobTitle.trim().isNotEmpty) 'jobTitle': jobTitle.trim(),
    }) as Map<String, dynamic>;
    return ((j['account'] as Map<String, dynamic>?)?['message'] as String?) ?? '';
  }

  Future<MyHr> myHr() async {
    final dynamic me = await _c.get('/hr/employees/me');
    if (me is! Map<String, dynamic> || me['id'] == null) return const MyHr();
    final String id = me['id'] as String;
    final Map<String, dynamic>? shift = me['shift'] as Map<String, dynamic>?;
    final List<dynamic> r = await Future.wait<dynamic>(<Future<dynamic>>[
      _c.get('/hr/employees/$id/documents'),
      _c.get('/hr/goals', query: <String, String?>{'employeeId': id}),
    ]);
    return MyHr(
      profile: EmployeeProfile(
        id: id,
        employeeCode: me['employeeCode'] as String? ?? '',
        fullName: me['fullName'] as String? ?? '',
        email: me['email'] as String? ?? '',
        phone: me['phone'] as String?,
        jobTitle: me['jobTitle'] as String?,
        department: me['department'] as String?,
        shiftName: shift?['name'] as String?,
        shiftStart: shift?['startTime'] as String?,
        shiftEnd: shift?['endTime'] as String?,
        annualLeaveDays: _num(me['annualLeaveDays']) ?? 0,
        sickLeaveDays: _num(me['sickLeaveDays']) ?? 0,
      ),
      documents: _list(r[0]).map((e) {
        final Map<String, dynamic> d = e as Map<String, dynamic>;
        return HrDocument(
            id: d['id'] as String,
            title: d['title'] as String? ?? '',
            category: d['category'] as String? ?? 'other',
            createdAt: _date(d['createdAt']) ?? DateTime.now());
      }).toList(),
      goals: _list(r[1]).map((e) => _goal(e as Map<String, dynamic>)).toList(),
    );
  }

  HrGoal _goal(Map<String, dynamic> g) => HrGoal(
        id: g['id'] as String,
        title: g['title'] as String? ?? '',
        description: g['description'] as String?,
        dueDate: _date(g['dueDate']),
        progress: (g['progress'] as num?)?.toInt() ?? 0,
        status: g['status'] as String? ?? 'active',
      );

  Future<String> documentUrl(String id) async =>
      ((await _c.get('/hr/documents/$id/url')) as Map<String, dynamic>)['signedUrl'] as String;

  Future<HrGoal> goalProgress(String id, int progress) async => _goal(
      await _c.post('/hr/goals/$id/progress', body: <String, dynamic>{'progress': progress}) as Map<String, dynamic>);
}
