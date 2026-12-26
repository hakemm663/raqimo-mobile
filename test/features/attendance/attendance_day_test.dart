import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/attendance/data/attendance_day_mapper.dart';
import 'package:raqimo/features/attendance/domain/entities/attendance_day.dart';
import 'package:raqimo/features/attendance/domain/entities/attendance_entities.dart';

void main() {
  final Map<String, dynamic> json = <String, dynamic>{
    'state': 'on_shift',
    'record': <String, dynamic>{
      'clock_in_at': '2027-01-10T08:00:00Z',
      'clock_out_at': null,
      'within_geofence': true,
      'work_mode': 'onsite',
    },
    'workMode': 'onsite',
    'breaks': <dynamic>[
      <String, dynamic>{'kind': 'lunch', 'startedAt': '2027-01-10T10:00:00Z', 'endedAt': '2027-01-10T10:30:00Z'},
      <String, dynamic>{'kind': 'prayer', 'startedAt': '2027-01-10T12:00:00Z', 'endedAt': null},
    ],
    'workedMinutes': 210,
    'presence': <String, dynamic>{'activeMinutes': 90},
    'shift': <String, dynamic>{'name': 'Morning', 'startTime': '09:00', 'endTime': '17:00'},
    'tasks': <String, dynamic>{
      'open': 1,
      'doneToday': 2,
      'now': <dynamic>[
        <String, dynamic>{'id': 't', 'title': 'Pack', 'status': 'in_progress', 'dueDate': null}
      ],
    },
  };
  final DateTime now = DateTime.utc(2027, 1, 10, 12, 20);

  test('the break, the totals and the tasks come from the server', () {
    final AttendanceToday d = attendanceTodayFrom(json);
    expect(d.currentBreak?.kind, BreakKind.prayer);
    expect(d.currentBreak!.lengthAt(now), const Duration(minutes: 20));
    expect(d.breaksAt(now), const Duration(minutes: 50));
    expect(d.workedAt(now), const Duration(minutes: 210));
    expect(d.partsAt(now).map((DayPart p) => (p.onBreak, p.length.inMinutes)),
        <(bool, int)>[(false, 120), (true, 30), (false, 90), (true, 20)]);
    expect((d.activeMinutes, d.tasksDone, d.tasks.single.inProgress), (90, 2, true));
  });

  test('a day nobody clocked out of has no hours', () {
    final AttendanceToday d = attendanceTodayFrom(<String, dynamic>{...json, 'missingCheckOut': true});
    expect(d.workedAt(now), Duration.zero);
    expect(d.partsAt(now), isEmpty);
  });

  test('an empty answer is a day not started', () {
    final AttendanceToday d = attendanceTodayFrom(<String, dynamic>{'state': 'not_started'});
    expect((d.state, d.currentBreak, d.workedAt(now)), (ShiftState.notStarted, null, Duration.zero));
  });

  test('the week is seven days, with a day split in two added together', () {
    final List<AttendanceDay> week = lastSevenDays(<AttendanceDay>[
      AttendanceDay(date: DateTime(2027, 1, 10), workedMinutes: 100),
      AttendanceDay(date: DateTime(2027, 1, 10), workedMinutes: 50),
      AttendanceDay(date: DateTime(2027, 1, 4), workedMinutes: 60, missingClockOut: true),
      AttendanceDay(date: DateTime(2027, 1, 3), workedMinutes: 999),
    ], DateTime(2027, 1, 10, 15));
    expect(week.length, 7);
    expect((week.first.workedMinutes, week.first.missingClockOut, week.last.workedMinutes), (60, true, 150));
  });
}
