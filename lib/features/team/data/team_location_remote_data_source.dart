import '../../../core/api/backend_api_client.dart';
import '../domain/entities/team_location.dart';

/// REST calls verified against raqimo-backend origin/main:
///   GET   /hr/overview              — admin; "Now" counts + directory
///   GET   /hr/team-locations        — manager; a pin per person who clocked in
///   GET   /workspace/context        — business.geofence (the workplace)
///   PATCH /workspace/profile        — geofenceLat/Lng/RadiusM (30..5000)
///   POST  /hr/employees/{id}/invite — NO body; email from the employee record
class TeamLocationRemoteDataSource {
  const TeamLocationRemoteDataSource(this._c);
  final BackendApiClient _c;

  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);
  static double? _num(dynamic v) =>
      v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
  static int? _int(dynamic v) =>
      v is num ? v.toInt() : (v is String ? int.tryParse(v) : null);
  static DateTime? _date(dynamic v) =>
      v is String ? DateTime.tryParse(v)?.toLocal() : null;

  Future<TeamOverview> overview() async {
    final Map<String, dynamic> m =
        await _c.get('/hr/overview') as Map<String, dynamic>;
    return TeamOverview(
      activeEmployees: _int(m['activeEmployees']) ?? 0,
      pendingLeave: _int(m['pendingLeave']) ?? 0,
      directory: (m['directory'] as List<dynamic>? ?? const <dynamic>[])
          .map((e) {
            final Map<String, dynamic> d = e as Map<String, dynamic>;
            return TeamDirectoryEntry(
              id: d['id'] as String? ?? '',
              fullName: d['fullName'] as String?,
              employeeCode: d['employeeCode'] as String?,
              jobTitle: d['jobTitle'] as String?,
              department: d['department'] as String?,
              state: teamStateFrom(d['today'] as String?),
            );
          })
          .where((TeamDirectoryEntry e) => e.id.isNotEmpty)
          .toList(),
    );
  }

  Future<List<TeamMemberLocation>> teamLocations() async =>
      _list(await _c.get('/hr/team-locations'))
          .map((e) {
            final Map<String, dynamic> m = e as Map<String, dynamic>;
            final DateTime? clockIn = _date(m['clockInAt']);
            return TeamMemberLocation(
              userId: m['userId'] as String? ?? '',
              name: m['name'] as String?,
              role: m['role'] as String?,
              lat: _num(m['lat']) ?? 0,
              lng: _num(m['lng']) ?? 0,
              withinGeofence: m['withinGeofence'] as bool?,
              clockInAt: clockIn ?? DateTime.now(),
              clockOutAt: _date(m['clockOutAt']),
            );
          })
          .where((TeamMemberLocation loc) => loc.userId.isNotEmpty)
          .toList();

  Future<CompanyGeofence?> geofence() async {
    final Map<String, dynamic> ctx =
        await _c.get('/workspace/context') as Map<String, dynamic>;
    final Map<String, dynamic>? g =
        (ctx['business'] as Map<String, dynamic>?)?['geofence'] as Map<String, dynamic>?;
    return _geofenceFrom(g?['lat'], g?['lng'], g?['radiusM']);
  }

  Future<CompanyGeofence?> setGeofence({
    required double lat,
    required double lng,
    required int radiusM,
  }) async {
    final Map<String, dynamic> r = await _c.patch('/workspace/profile', body: <String, dynamic>{
      'geofenceLat': lat,
      'geofenceLng': lng,
      'geofenceRadiusM': radiusM,
    }) as Map<String, dynamic>;
    return _geofenceFrom(r['geofence_lat'], r['geofence_lng'], r['geofence_radius_m']);
  }

  static CompanyGeofence? _geofenceFrom(dynamic lat, dynamic lng, dynamic radius) {
    final double? la = _num(lat);
    final double? ln = _num(lng);
    if (la == null || ln == null) return null;
    return CompanyGeofence(lat: la, lng: ln, radiusM: _int(radius) ?? 100);
  }

  /// POST /hr/employees/{id}/invite — no body.
  Future<void> inviteEmployee(String employeeId) =>
      _c.post('/hr/employees/$employeeId/invite', body: const <String, dynamic>{});
}
