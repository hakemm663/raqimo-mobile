import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/team_location.dart';
import '../../domain/usecases/team_location_usecases.dart';

/// Everything the Team page shows at once. [overview] is the backbone (counts +
/// people); [locations] and [geofence] carry their own failure so the map can
/// retry on its own without taking the whole page down.
typedef TeamBoard = ({
  TeamOverview overview,
  List<LeaveRequest> pendingLeave,
  Either<Failure, List<TeamMemberLocation>> locations,
  Either<Failure, CompanyGeofence?> geofence,
});

/// Result of a "set my workplace" attempt: [located] is false when the device
/// gave no position, so the UI can explain instead of showing a server error.
typedef SetWorkplaceResult = ({bool ok, bool located});

sealed class TeamBoardState {
  const TeamBoardState();
}

final class TeamBoardLoading extends TeamBoardState {
  const TeamBoardLoading();
}

final class TeamBoardFailed extends TeamBoardState {
  const TeamBoardFailed(this.failure);
  final Failure failure;
}

final class TeamBoardLoaded extends TeamBoardState {
  const TeamBoardLoaded(this.data, {this.busy = false, this.actionError});
  final TeamBoard data;
  final bool busy;
  final Failure? actionError;

  TeamBoardLoaded copyWith({TeamBoard? data, bool? busy, Failure? actionError}) =>
      TeamBoardLoaded(data ?? this.data, busy: busy ?? this.busy, actionError: actionError);
}

class TeamBoardCubit extends Cubit<TeamBoardState> {
  TeamBoardCubit(
    this._overview,
    this._leave,
    this._locations,
    this._geofence,
    this._decide,
    this._create,
    this._setGeofence,
    this._position,
  ) : super(const TeamBoardLoading());

  final GetTeamOverview _overview;
  final GetLeave _leave;
  final GetTeamLocations _locations;
  final GetCompanyGeofence _geofence;
  final DecideLeave _decide;
  final CreateEmployee _create;
  final SetCompanyGeofence _setGeofence;
  final GetCurrentPosition _position;

  Timer? _timer;
  int _run = 0;

  Future<void> load({bool quiet = false}) async {
    final int run = ++_run;
    final bool keep = quiet && state is TeamBoardLoaded;
    if (!keep) emit(const TeamBoardLoading());

    final (
      Either<Failure, TeamOverview> ov,
      Either<Failure, List<LeaveRequest>> lv,
      Either<Failure, List<TeamMemberLocation>> loc,
      Either<Failure, CompanyGeofence?> geo,
    ) = await (
      _overview(const NoParams()),
      _leave(const NoParams()),
      _locations(const NoParams()),
      _geofence(const NoParams()),
    ).wait;
    if (isClosed || run != _run) return;

    final TeamOverview? overview = ov.toNullable();
    if (overview == null) {
      if (!keep) emit(TeamBoardFailed(ov.getLeft().toNullable()!));
      return;
    }
    emit(TeamBoardLoaded((
      overview: overview,
      pendingLeave:
          lv.getOrElse((_) => const <LeaveRequest>[]).where((LeaveRequest r) => r.status == 'pending').toList(),
      locations: loc,
      geofence: geo,
    )));
  }

  /// Refreshes only the map parts, keeping the people list and counts on screen.
  Future<void> reloadMap() async {
    if (state is! TeamBoardLoaded) return;
    final (Either<Failure, List<TeamMemberLocation>> loc, Either<Failure, CompanyGeofence?> geo) =
        await (_locations(const NoParams()), _geofence(const NoParams())).wait;
    if (isClosed || state is! TeamBoardLoaded) return;
    final TeamBoardLoaded s = state as TeamBoardLoaded;
    emit(s.copyWith(data: (
      overview: s.data.overview,
      pendingLeave: s.data.pendingLeave,
      locations: loc,
      geofence: geo,
    )));
  }

  void startPolling({Duration interval = const Duration(seconds: 30)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => unawaited(load(quiet: true)));
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<bool> _act(Future<Either<Failure, Object?>> Function() run, {bool reload = true}) async {
    if (state is! TeamBoardLoaded) return false;
    emit((state as TeamBoardLoaded).copyWith(busy: true));
    final Either<Failure, Object?> r = await run();
    if (isClosed) return false;
    return r.fold((Failure f) {
      if (state is TeamBoardLoaded) emit((state as TeamBoardLoaded).copyWith(actionError: f));
      return false;
    }, (_) {
      if (reload) unawaited(load(quiet: true));
      return true;
    });
  }

  Future<bool> decide(String id, bool approve) => _act(() => _decide((id: id, approve: approve)));

  Future<bool> addEmployee(String name, String email, WorkRole role, String? jobTitle) =>
      _act(() => _create((name: name, email: email, role: role, jobTitle: jobTitle)));

  /// Reads the device position once (only here) and saves it as the workplace.
  Future<SetWorkplaceResult> setWorkplace(int radiusM) async {
    final GeoPoint? at = await _position();
    if (at == null) return (ok: false, located: false);
    final bool ok = await _act(
      () => _setGeofence((lat: at.lat, lng: at.lng, radiusM: radiusM)),
      reload: false,
    );
    if (ok) await reloadMap();
    return (ok: ok, located: true);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
