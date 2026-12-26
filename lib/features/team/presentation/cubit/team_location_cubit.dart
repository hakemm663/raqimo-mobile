import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/team_location.dart';
import '../../domain/usecases/team_location_usecases.dart';

// ---------------------------------------------------------------------------
// Sealed state — team locations
// ---------------------------------------------------------------------------

sealed class TeamLocationState {
  const TeamLocationState();
}

final class TeamLocationLoading extends TeamLocationState {
  const TeamLocationLoading();
}

final class TeamLocationLoaded extends TeamLocationState {
  const TeamLocationLoaded(this.locations, {this.refreshing = false});
  final List<TeamMemberLocation> locations;
  final bool refreshing;
}

final class TeamLocationEmpty extends TeamLocationState {
  const TeamLocationEmpty();
}

final class TeamLocationFailed extends TeamLocationState {
  const TeamLocationFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Sealed state — invite action
// ---------------------------------------------------------------------------

sealed class InviteState {
  const InviteState();
}

final class InviteIdle extends InviteState {
  const InviteIdle();
}

final class InviteBusy extends InviteState {
  const InviteBusy();
}

final class InviteDone extends InviteState {
  const InviteDone();
}

final class InviteFailed extends InviteState {
  const InviteFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// TeamLocationCubit — polls every 30 s, stops on close
// ---------------------------------------------------------------------------

class TeamLocationCubit extends Cubit<TeamLocationState> {
  TeamLocationCubit(this._get) : super(const TeamLocationLoading());
  final GetTeamLocations _get;
  Timer? _timer;

  Future<void> load({bool quiet = false}) async {
    if (!quiet || state is! TeamLocationLoaded) emit(const TeamLocationLoading());
    final Either<Failure, List<TeamMemberLocation>> r =
        await _get(const NoParams());
    if (isClosed) return;
    emit(r.fold(
      TeamLocationFailed.new,
      (list) => list.isEmpty ? const TeamLocationEmpty() : TeamLocationLoaded(list),
    ));
  }

  void startPolling({Duration interval = const Duration(seconds: 30)}) {
    _timer?.cancel();
    unawaited(load(quiet: true));
    _timer = Timer.periodic(interval, (_) => _refresh());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _refresh() async {
    final TeamLocationState s = state;
    if (s is TeamLocationLoaded) emit(TeamLocationLoaded(s.locations, refreshing: true));
    final Either<Failure, List<TeamMemberLocation>> r =
        await _get(const NoParams());
    if (isClosed) return;
    emit(r.fold(
      (f) => s, // keep last good data on a background refresh error
      (list) => list.isEmpty ? const TeamLocationEmpty() : TeamLocationLoaded(list),
    ));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

// ---------------------------------------------------------------------------
// InviteCubit — dedicated cubit with double-submit guard
// ---------------------------------------------------------------------------

class InviteCubit extends Cubit<InviteState> {
  InviteCubit(this._invite) : super(const InviteIdle());
  final InviteEmployee _invite;

  /// Triggers login-invitation for an existing employee. No form data needed.
  Future<bool> invite(String employeeId) async {
    if (state is InviteBusy) return false; // double-submit guard
    emit(const InviteBusy());
    final Either<Failure, Unit> r = await _invite(employeeId);
    if (isClosed) return false;
    return r.fold((f) {
      emit(InviteFailed(f));
      return false;
    }, (_) {
      emit(const InviteDone());
      return true;
    });
  }

  void reset() => emit(const InviteIdle());
}
