// Attendance entities (pure Dart — no Flutter imports).
// WorkspaceAccess, AttendanceToday, ShiftState stay in workspace; this feature
// wraps the richer attendance actions (break, ping, away).

enum AttendanceMode { onsite, remote }

AttendanceMode attendanceModeFrom(String? v) =>
    v == 'onsite' ? AttendanceMode.onsite : AttendanceMode.remote;

enum BreakKind { lunch, prayer, short, other, away }

BreakKind breakKindFrom(String? v) =>
    BreakKind.values.firstWhere((k) => k.name == v, orElse: () => BreakKind.other);
