import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/hr/data/employee_mapper.dart';
import 'package:raqimo/features/hr/domain/entities/employee.dart';

void main() {
  group('employeeFrom', () {
    test('maps the full record and flattens the shift', () {
      final Employee e = employeeFrom(<String, dynamic>{
        'id': 'emp1',
        'userId': 'u1',
        'employeeCode': 'E-007',
        'fullName': 'Mona Khaled',
        'email': 'mona@shop.com',
        'phone': '01001234567',
        'jobTitle': 'Cashier',
        'department': 'Front desk',
        'employmentType': 'full_time',
        'workMode': 'onsite',
        'startDate': '2025-03-01',
        'status': 'active',
        'accessRole': 'cashier',
        'shift': <String, dynamic>{'name': 'Morning', 'startTime': '09:00', 'endTime': '17:00'},
        'annualLeaveDays': 21,
        'sickLeaveDays': 7,
        'hasLogin': true,
      });
      expect(e.id, 'emp1');
      expect(e.userId, 'u1');
      expect(e.employeeCode, 'E-007');
      expect(e.jobTitle, 'Cashier');
      expect(e.shiftName, 'Morning');
      expect(e.shiftStart, '09:00');
      expect(e.annualLeaveDays, 21);
      expect(e.sickLeaveDays, 7);
      expect(e.hasLogin, isTrue);
      expect(e.isArchived, isFalse);
    });

    test('keeps missing optional fields null, never zero; no login means no user id', () {
      final Employee e = employeeFrom(<String, dynamic>{
        'id': 'emp2',
        'employeeCode': 'E-008',
        'fullName': 'Sayed',
        'email': 'sayed@shop.com',
        'status': 'archived',
      });
      expect(e.userId, isNull);
      expect(e.phone, isNull);
      expect(e.jobTitle, isNull);
      expect(e.annualLeaveDays, isNull);
      expect(e.sickLeaveDays, isNull);
      expect(e.hasLogin, isFalse);
      expect(e.isArchived, isTrue);
    });
  });

  group('employeeDayFrom', () {
    test('reads clock times, worked/break minutes and the missing-out flag', () {
      final EmployeeDay d = employeeDayFrom(<String, dynamic>{
        'work_date': '2026-12-20',
        'clock_in_at': '2026-12-20T09:00:00.000Z',
        'clock_out_at': '2026-12-20T17:30:00.000Z',
        'workedMinutes': 480,
        'breakMinutes': 30,
        'missingCheckOut': false,
        'breaks': <dynamic>[
          <String, dynamic>{
            'kind': 'lunch',
            'startedAt': '2026-12-20T12:00:00.000Z',
            'endedAt': '2026-12-20T12:30:00.000Z'
          },
        ],
      });
      expect(d.date, DateTime(2026, 12, 20));
      expect(d.clockIn, isNotNull);
      expect(d.clockOut, isNotNull);
      expect(d.workedMinutes, 480);
      expect(d.breakMinutes, 30);
      expect(d.missingClockOut, isFalse);
      expect(d.onBreakNow, isFalse);
    });

    test('an unfinished break means on a break now', () {
      final EmployeeDay d = employeeDayFrom(<String, dynamic>{
        'work_date': '2026-12-21',
        'clock_in_at': '2026-12-21T09:00:00.000Z',
        'workedMinutes': 120,
        'breaks': <dynamic>[
          <String, dynamic>{'kind': 'prayer', 'startedAt': '2026-12-21T11:00:00.000Z', 'endedAt': null},
        ],
      });
      expect(d.clockOut, isNull);
      expect(d.onBreakNow, isTrue);
    });
  });

  group('employeeFieldsBody', () {
    test('sends only set fields and trims text', () {
      final Map<String, dynamic> body = employeeFieldsBody(const EmployeeFields(
        fullName: '  Mona  ',
        jobTitle: 'Lead',
        annualLeaveDays: 25,
      ));
      expect(body['fullName'], 'Mona');
      expect(body['jobTitle'], 'Lead');
      expect(body['annualLeaveDays'], 25);
      expect(body.containsKey('phone'), isFalse);
      expect(body.containsKey('workMode'), isFalse);
    });
  });

  group('todayStateOf', () {
    final DateTime today = DateTime(2026, 12, 25, 14);
    EmployeeDay day({DateTime? inAt, DateTime? outAt, bool onBreak = false}) => EmployeeDay(
          date: DateTime(2026, 12, 25),
          clockIn: inAt,
          clockOut: outAt,
          workedMinutes: 120,
          breakMinutes: 0,
          onBreakNow: onBreak,
        );

    test('no row is not in', () => expect(todayStateOf(null, today), EmployeeTodayState.notIn));
    test('clocked in, no out is working',
        () => expect(todayStateOf(day(inAt: DateTime(2026, 12, 25, 9)), today), EmployeeTodayState.working));
    test(
        'an open break is on a break',
        () => expect(
            todayStateOf(day(inAt: DateTime(2026, 12, 25, 9), onBreak: true), today), EmployeeTodayState.onBreak));
    test(
        'clocked out is done',
        () => expect(todayStateOf(day(inAt: DateTime(2026, 12, 25, 9), outAt: DateTime(2026, 12, 25, 17)), today),
            EmployeeTodayState.done));
    test(
        'a row from another day is not in',
        () => expect(
            todayStateOf(
                EmployeeDay(
                    date: DateTime(2026, 12, 24),
                    clockIn: DateTime(2026, 12, 24, 9),
                    workedMinutes: 100,
                    breakMinutes: 0),
                today),
            EmployeeTodayState.notIn));
  });
}
