import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/address_result.dart';
import '../../domain/entities/team_location.dart';
import '../../domain/usecases/address_usecases.dart';
import '../../domain/usecases/team_location_usecases.dart';
import '../../domain/workplace_distance.dart';

sealed class WorkplaceState {
  const WorkplaceState();
}

final class WorkplaceLoading extends WorkplaceState {
  const WorkplaceLoading();
}

/// The card can always render from here. [geofence] is Left only when the server
/// could not be reached, so the card shows an honest message instead of a blank
/// box; Right(null) means no workplace is set yet.
final class WorkplaceReady extends WorkplaceState {
  const WorkplaceReady({
    required this.isManager,
    required this.geofence,
    this.people = const <TeamMemberLocation>[],
    this.myLocation,
    this.distanceM,
  });
  final bool isManager;
  final Either<Failure, CompanyGeofence?> geofence;
  final List<TeamMemberLocation> people;
  final GeoPoint? myLocation;

  /// Metres from [myLocation] to the workplace; null until "Where am I?" is used.
  final double? distanceM;

  CompanyGeofence? get workplace => geofence.getOrElse((_) => null);
  bool get offline => geofence.isLeft();

  WorkplaceReady copyWith({GeoPoint? myLocation, double? distanceM}) => WorkplaceReady(
        isManager: isManager,
        geofence: geofence,
        people: people,
        myLocation: myLocation ?? this.myLocation,
        distanceM: distanceM ?? this.distanceM,
      );
}

typedef WhereAmIResult = ({bool located, double? distanceM});

class WorkplaceCubit extends Cubit<WorkplaceState> {
  WorkplaceCubit(
    this._access,
    this._geofence,
    this._locations,
    this._position,
    this._setGeofence,
    this._search,
  ) : super(const WorkplaceLoading());

  final GetWorkspaceAccess _access;
  final GetCompanyGeofence _geofence;
  final GetTeamLocations _locations;
  final GetCurrentPosition _position;
  final SetCompanyGeofence _setGeofence;
  final SearchAddress _search;

  Future<void> load() async {
    emit(const WorkplaceLoading());
    final (Either<Failure, WorkspaceAccess> acc, Either<Failure, CompanyGeofence?> geo) =
        await (_access(const NoParams()), _geofence(const NoParams())).wait;
    if (isClosed) return;
    final bool isManager = acc.map((WorkspaceAccess a) => a.isManager).getOrElse((_) => false);
    // Only a manager may read team locations (RLS); others see just the workplace.
    final List<TeamMemberLocation> people = isManager
        ? (await _locations(const NoParams())).getOrElse((_) => const <TeamMemberLocation>[])
        : const <TeamMemberLocation>[];
    if (isClosed) return;
    emit(WorkplaceReady(isManager: isManager, geofence: geo, people: people));
  }

  /// Reads the device position ONCE (only here, on an explicit tap) and shows the
  /// distance to the workplace. Never reads location on open or in the background.
  Future<WhereAmIResult> whereAmI() async {
    final WorkplaceState s = state;
    if (s is! WorkplaceReady) return (located: false, distanceM: null);
    final GeoPoint? at = await _position();
    if (at == null || isClosed) return (located: false, distanceM: null);
    final CompanyGeofence? g = s.workplace;
    final double? d = g == null ? null : distanceMeters(at.lat, at.lng, g.lat, g.lng);
    emit(s.copyWith(myLocation: at, distanceM: d));
    return (located: true, distanceM: d);
  }

  /// Reads the device position once, for the editor to drop the pin. Only on an
  /// explicit tap; never on open, never in the background.
  Future<GeoPoint?> currentPosition() => _position();

  Future<bool> save({required double lat, required double lng, required int radiusM}) async {
    final Either<Failure, CompanyGeofence?> r =
        await _setGeofence((lat: lat, lng: lng, radiusM: radiusM));
    if (isClosed) return false;
    final bool ok = r.isRight();
    if (ok) await load();
    return ok;
  }

  Future<Either<Failure, List<AddressResult>>> searchAddress(String query) => _search(query);
}
