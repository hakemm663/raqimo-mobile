import '../domain/entities/employee.dart';

/// GET /hr/employees/:id — camelCase from hr-people.service.ts toEmployee.
Employee employeeFrom(Map<String, dynamic> j) {
  final Map<String, dynamic>? shift = j['shift'] as Map<String, dynamic>?;
  return Employee(
    id: j['id'] as String,
    userId: j['userId'] as String?,
    employeeCode: j['employeeCode'] as String? ?? '',
    fullName: j['fullName'] as String? ?? '',
    email: j['email'] as String? ?? '',
    phone: _str(j['phone']),
    jobTitle: _str(j['jobTitle']),
    department: _str(j['department']),
    employmentType: _str(j['employmentType']),
    workMode: _str(j['workMode']),
    startDate: _date(j['startDate']),
    accessRole: _str(j['accessRole']),
    shiftId: _str(j['shiftId']),
    shiftName: _str(shift?['name']),
    shiftStart: _str(shift?['startTime']),
    shiftEnd: _str(shift?['endTime']),
    annualLeaveDays: _num(j['annualLeaveDays']),
    sickLeaveDays: _num(j['sickLeaveDays']),
    hasLogin: j['hasLogin'] == true || j['userId'] != null,
    status: j['status'] as String? ?? 'active',
  );
}

/// One row of GET /hr/attendance (snake-case columns + derived fields).
EmployeeDay employeeDayFrom(Map<String, dynamic> j) {
  final List<dynamic> breaks = j['breaks'] as List<dynamic>? ?? const <dynamic>[];
  return EmployeeDay(
    date: DateTime.parse(j['work_date'] as String),
    clockIn: _time(j['clock_in_at']),
    clockOut: _time(j['clock_out_at']),
    workedMinutes: _int(j['workedMinutes']) ?? 0,
    breakMinutes: _int(j['breakMinutes']) ?? 0,
    missingClockOut: j['missingCheckOut'] == true,
    onBreakNow: breaks.any((dynamic b) => (b as Map<String, dynamic>)['endedAt'] == null),
  );
}

/// EmployeeFields → the PATCH body. Only set fields are sent.
Map<String, dynamic> employeeFieldsBody(EmployeeFields f) => <String, dynamic>{
      if (f.fullName != null) 'fullName': f.fullName!.trim(),
      if (f.phone != null) 'phone': f.phone!.trim(),
      if (f.jobTitle != null) 'jobTitle': f.jobTitle!.trim(),
      if (f.department != null) 'department': f.department!.trim(),
      if (f.employmentType != null) 'employmentType': f.employmentType,
      if (f.workMode != null) 'workMode': f.workMode,
      if (f.startDate != null) 'startDate': f.startDate!.toIso8601String().substring(0, 10),
      if (f.annualLeaveDays != null) 'annualLeaveDays': f.annualLeaveDays,
      if (f.sickLeaveDays != null) 'sickLeaveDays': f.sickLeaveDays,
      if (f.shift case (:final String? id)) 'shiftId': id,
    };

String? _str(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
int? _int(dynamic v) => (v as num?)?.toInt();
double? _num(dynamic v) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
DateTime? _date(dynamic v) => v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
