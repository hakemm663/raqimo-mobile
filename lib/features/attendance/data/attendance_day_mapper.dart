import '../domain/entities/attendance_day.dart';
import '../domain/entities/attendance_entities.dart';

/// GET /hr/attendance/today
AttendanceToday attendanceTodayFrom(Map<String, dynamic> j) {
  final Map<String, dynamic>? record = j['record'] as Map<String, dynamic>?;
  final Map<String, dynamic>? shift = j['shift'] as Map<String, dynamic>?;
  final Map<String, dynamic>? work = j['tasks'] as Map<String, dynamic>?;
  final Map<String, dynamic>? presence = j['presence'] as Map<String, dynamic>?;
  return AttendanceToday(
    state: switch (j['state']) {
      'on_shift' => ShiftState.onShift,
      'done' => ShiftState.done,
      _ => ShiftState.notStarted,
    },
    workedMinutes: _int(j['workedMinutes']) ?? 0,
    clockIn: _time(record?['clock_in_at']),
    clockOut: _time(record?['clock_out_at']),
    onSite: record?['within_geofence'] as bool?,
    remoteToday: record?['work_mode'] == 'remote',
    breaks: <AttendanceBreak>[
      for (final dynamic b in j['breaks'] as List<dynamic>? ?? const <dynamic>[])
        if (_time((b as Map<String, dynamic>)['startedAt']) case final DateTime start)
          AttendanceBreak(kind: breakKindFrom(b['kind'] as String?), start: start, end: _time(b['endedAt'])),
    ],
    activeMinutes: _int(presence?['activeMinutes']),
    missingClockOut: j['missingCheckOut'] == true,
    workMode: switch (j['workMode']) {
      'onsite' => WorkMode.onsite,
      'remote' => WorkMode.remote,
      _ => WorkMode.hybrid,
    },
    shiftName: shift?['name'] as String?,
    shiftStart: shift?['startTime'] as String?,
    shiftEnd: shift?['endTime'] as String?,
    tasksDone: _int(work?['doneToday']) ?? 0,
    tasksOpen: _int(work?['open']) ?? 0,
    tasks: <AttendanceTask>[
      for (final dynamic t in work?['now'] as List<dynamic>? ?? const <dynamic>[])
        AttendanceTask(
          id: (t as Map<String, dynamic>)['id'] as String,
          title: t['title'] as String? ?? '',
          inProgress: t['status'] == 'in_progress',
          dueDate: _time(t['dueDate']),
        ),
    ],
  );
}

/// One row of GET /hr/attendance.
AttendanceDay attendanceDayFrom(Map<String, dynamic> j) => AttendanceDay(
      date: DateTime.parse(j['work_date'] as String),
      workedMinutes: _int(j['workedMinutes']) ?? 0,
      missingClockOut: j['missingCheckOut'] == true,
    );

int? _int(dynamic v) => (v as num?)?.toInt();
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
