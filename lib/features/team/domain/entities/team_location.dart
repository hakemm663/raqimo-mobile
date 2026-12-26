// Team entities (pure Dart — no Flutter imports).

/// One person's state today, as GET /hr/overview reports it per employee.
/// Never invented: an unknown server value falls back to [notIn].
enum TeamState { present, late, checkedOut, onLeave, notIn }

TeamState teamStateFrom(String? v) => switch (v) {
      'present' => TeamState.present,
      'late' => TeamState.late,
      'checked_out' => TeamState.checkedOut,
      'on_leave' => TeamState.onLeave,
      _ => TeamState.notIn,
    };

/// A marker on the live team map (GET /hr/team-locations). The server gives the
/// clock times and whether the spot was inside the work area; there is no
/// position timestamp, so freshness is read from the clock state, never faked.
class TeamMemberLocation {
  const TeamMemberLocation({
    required this.userId,
    required this.lat,
    required this.lng,
    required this.clockInAt,
    this.name,
    this.role,
    this.withinGeofence,
    this.clockOutAt,
  });
  final String userId;
  final String? name;
  final String? role;
  final double lat;
  final double lng;

  /// Null when the server could not say if the spot was inside the work area.
  final bool? withinGeofence;
  final DateTime clockInAt;
  final DateTime? clockOutAt;

  /// Has left for the day — the position is the last known one, not current.
  bool get checkedOut => clockOutAt != null;
}

/// The business geofence: where the team clocks in and how far around counts as
/// on site. Null (not the object) when the owner has not set a workplace.
class CompanyGeofence {
  const CompanyGeofence({required this.lat, required this.lng, required this.radiusM});
  final double lat;
  final double lng;
  final int radiusM;
}

/// One row of the people list (GET /hr/overview `directory`).
class TeamDirectoryEntry {
  const TeamDirectoryEntry({
    required this.id,
    required this.state,
    this.fullName,
    this.employeeCode,
    this.jobTitle,
    this.department,
  });

  /// The employee id — opens `/team/<id>`.
  final String id;
  final String? fullName;
  final String? employeeCode;
  final String? jobTitle;
  final String? department;
  final TeamState state;

  String get label => (fullName?.isNotEmpty ?? false) ? fullName! : (employeeCode ?? '—');
}

/// Today's team snapshot (GET /hr/overview). Counts drive the "Now" summary and
/// come straight from the server; the per-state counts are derived from
/// [directory] so the chips always match the list.
class TeamOverview {
  const TeamOverview({
    required this.activeEmployees,
    required this.pendingLeave,
    required this.directory,
  });
  final int activeEmployees;
  final int pendingLeave;
  final List<TeamDirectoryEntry> directory;

  int countOf(TeamState state) => directory.where((TeamDirectoryEntry e) => e.state == state).length;
}

// EmployeeInvite entity removed: POST /hr/employees/{id}/invite takes NO body.
// The controller calls inviteLogin(token, userId, businessId, employeeId) —
// email comes from the existing employee record. No data is collected from a form.
