// Employee detail entities (pure Dart — no Flutter imports).
// Shapes mirror hr-people.service.ts toEmployee and hr.service list rows.
// Numbers from the server are never recomputed here; null stays null.

/// One employee's full record, as GET /hr/employees/:id returns it.
class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.status,
    this.userId,
    this.phone,
    this.jobTitle,
    this.department,
    this.employmentType,
    this.workMode,
    this.startDate,
    this.accessRole,
    this.shiftId,
    this.shiftName,
    this.shiftStart,
    this.shiftEnd,
    this.annualLeaveDays,
    this.sickLeaveDays,
    this.hasLogin = false,
  });

  final String id;

  /// The auth user id; null for a record with no login yet.
  final String? userId;
  final String employeeCode;
  final String fullName;
  final String email;
  final String? phone;
  final String? jobTitle;
  final String? department;

  /// 'full_time' | 'part_time' | 'contract' | 'intern', or null.
  final String? employmentType;

  /// 'onsite' | 'remote' | 'hybrid', or null.
  final String? workMode;
  final DateTime? startDate;
  final String? accessRole;
  final String? shiftId;
  final String? shiftName;

  /// Wall-clock times such as "09:00".
  final String? shiftStart;
  final String? shiftEnd;

  /// Leave balances, null when the server did not send them.
  final double? annualLeaveDays;
  final double? sickLeaveDays;
  final bool hasLogin;

  /// 'active' | 'archived'.
  final String status;

  bool get isArchived => status == 'archived';
}

/// The fields PATCH /hr/employees/:id (EmployeeFieldsDto) accepts here.
/// Only the ones a non-null value is sent; a trimmed empty string clears a field.
class EmployeeFields {
  const EmployeeFields({
    this.fullName,
    this.phone,
    this.jobTitle,
    this.department,
    this.employmentType,
    this.workMode,
    this.startDate,
    this.annualLeaveDays,
    this.sickLeaveDays,
    this.shift,
  });

  final String? fullName;
  final String? phone;
  final String? jobTitle;
  final String? department;
  final String? employmentType;
  final String? workMode;
  final DateTime? startDate;
  final double? annualLeaveDays;
  final double? sickLeaveDays;

  /// Null leaves the shift as it is; an id of null takes the person off it.
  final ({String? id})? shift;
}

/// A worked day with its clock times and breaks, from GET /hr/attendance rows.
class EmployeeDay {
  const EmployeeDay({
    required this.date,
    required this.workedMinutes,
    required this.breakMinutes,
    this.clockIn,
    this.clockOut,
    this.missingClockOut = false,
    this.onBreakNow = false,
  });

  final DateTime date;
  final DateTime? clockIn;
  final DateTime? clockOut;
  final int workedMinutes;
  final int breakMinutes;
  final bool missingClockOut;

  /// A break that has started but not ended (only meaningful for today).
  final bool onBreakNow;
}

enum EmployeeTodayState { notIn, working, onBreak, done }

/// Today is [day] when its date is [today]; otherwise the person has not clocked in.
EmployeeTodayState todayStateOf(EmployeeDay? day, DateTime today) {
  if (day == null ||
      day.clockIn == null ||
      !(day.date.year == today.year && day.date.month == today.month && day.date.day == today.day)) {
    return EmployeeTodayState.notIn;
  }
  if (day.clockOut != null) return EmployeeTodayState.done;
  if (day.onBreakNow) return EmployeeTodayState.onBreak;
  return EmployeeTodayState.working;
}
