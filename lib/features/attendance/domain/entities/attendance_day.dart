import 'attendance_entities.dart';

enum ShiftState { notStarted, onShift, done }

enum WorkMode { onsite, remote, hybrid }

class AttendanceBreak {
  const AttendanceBreak({required this.kind, required this.start, this.end});
  final BreakKind kind;
  final DateTime start;

  /// Null while the break is still going.
  final DateTime? end;

  Duration lengthAt(DateTime now) => _positive((end ?? now).difference(start));
}

class AttendanceTask {
  const AttendanceTask({required this.id, required this.title, required this.inProgress, this.dueDate});
  final String id;
  final String title;
  final bool inProgress;
  final DateTime? dueDate;
}

/// One stretch of the day, in order: at work, or on a break.
typedef DayPart = ({bool onBreak, Duration length});

/// The signed-in person's working day, as the server knows it. The break they are on
/// comes from here and never from what was tapped on this phone.
class AttendanceToday {
  const AttendanceToday({
    required this.state,
    required this.workedMinutes,
    this.clockIn,
    this.clockOut,
    this.onSite,
    this.breaks = const <AttendanceBreak>[],
    this.activeMinutes,
    this.missingClockOut = false,
    this.workMode = WorkMode.hybrid,
    this.remoteToday = false,
    this.shiftName,
    this.shiftStart,
    this.shiftEnd,
    this.tasksDone = 0,
    this.tasksOpen = 0,
    this.tasks = const <AttendanceTask>[],
  });

  final ShiftState state;
  final int workedMinutes;
  final DateTime? clockIn;
  final DateTime? clockOut;
  final bool? onSite;
  final List<AttendanceBreak> breaks;

  /// Null when Raqimo measured nothing today.
  final int? activeMinutes;
  final bool missingClockOut;
  final WorkMode workMode;
  final bool remoteToday;
  final String? shiftName;

  /// Wall-clock times such as "09:00".
  final String? shiftStart;
  final String? shiftEnd;
  final int tasksDone;
  final int tasksOpen;
  final List<AttendanceTask> tasks;

  AttendanceBreak? get currentBreak {
    if (state != ShiftState.onShift) return null;
    for (final AttendanceBreak b in breaks) {
      if (b.end == null) return b;
    }
    return null;
  }

  Duration breaksAt(DateTime now) => breaks.fold(
      Duration.zero, (Duration sum, AttendanceBreak b) => sum + b.lengthAt(clockOut ?? now));

  /// Time worked without breaks. Nothing is counted when the end of the day is unknown.
  Duration workedAt(DateTime now) {
    final DateTime? start = clockIn;
    if (start == null || missingClockOut) return Duration.zero;
    return _positive((clockOut ?? now).difference(start) - breaksAt(now));
  }

  List<DayPart> partsAt(DateTime now) {
    final DateTime? start = clockIn;
    if (start == null || missingClockOut) return const <DayPart>[];
    final DateTime end = clockOut ?? now;
    final List<DayPart> parts = <DayPart>[];
    DateTime at = start;
    for (final AttendanceBreak b in breaks) {
      parts
        ..add((onBreak: false, length: _positive(b.start.difference(at))))
        ..add((onBreak: true, length: b.lengthAt(end)));
      at = b.end ?? end;
    }
    parts.add((onBreak: false, length: _positive(end.difference(at))));
    return parts.where((DayPart p) => p.length > Duration.zero).toList();
  }
}

/// A past day, for the week view.
class AttendanceDay {
  const AttendanceDay({required this.date, required this.workedMinutes, this.missingClockOut = false});
  final DateTime date;
  final int workedMinutes;
  final bool missingClockOut;
}

/// The seven days ending on [today], oldest first. A day without a record has no hours;
/// two records on one day are added together.
List<AttendanceDay> lastSevenDays(List<AttendanceDay> rows, DateTime today) => <AttendanceDay>[
      for (int back = 6; back >= 0; back--)
        rows
            .where((AttendanceDay r) => _sameDay(r.date, DateTime(today.year, today.month, today.day - back)))
            .fold(
              AttendanceDay(date: DateTime(today.year, today.month, today.day - back), workedMinutes: 0),
              (AttendanceDay sum, AttendanceDay r) => AttendanceDay(
                date: sum.date,
                workedMinutes: sum.workedMinutes + r.workedMinutes,
                missingClockOut: sum.missingClockOut || r.missingClockOut,
              ),
            ),
    ];

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

Duration _positive(Duration d) => d.isNegative ? Duration.zero : d;
