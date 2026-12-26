import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/team_location.dart';

abstract interface class TeamLocationRepository {
  /// Today's team overview (counts + directory) — GET /hr/overview (admin).
  Future<Either<Failure, TeamOverview>> overview();

  /// Live positions of people who clocked in today — GET /hr/team-locations.
  Future<Either<Failure, List<TeamMemberLocation>>> teamLocations();

  /// The business geofence, or null when no workplace is set —
  /// GET /workspace/context (`business.geofence`).
  Future<Either<Failure, CompanyGeofence?>> geofence();

  /// Sets the workplace centre and radius — PATCH /workspace/profile.
  Future<Either<Failure, CompanyGeofence?>> setGeofence({
    required double lat,
    required double lng,
    required int radiusM,
  });

  /// POST /hr/employees/{id}/invite — no body; the email comes from the record.
  Future<Either<Failure, Unit>> inviteEmployee(String employeeId);
}
