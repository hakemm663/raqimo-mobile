import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/domain/usecases/attendance_action_usecases.dart';
import '../../domain/entities/workspace_entities.dart';
import '../../domain/usecases/workspace_usecases.dart';

/// Generic load/act state for the Business OS screens (sealed, no codegen).
sealed class OsState<T> {
  const OsState();
}

final class OsLoading<T> extends OsState<T> {
  const OsLoading();
}

final class OsLoaded<T> extends OsState<T> {
  const OsLoaded(this.data, {this.busy = false, this.actionError});
  final T data;
  final bool busy;

  /// The last failed action (shown as a snackbar, data stays on screen).
  final Failure? actionError;
}

final class OsFailed<T> extends OsState<T> {
  const OsFailed(this.failure);
  final Failure failure;
}

/// Shared load + "run an action then reload" behaviour.
abstract class _OsCubit<T> extends Cubit<OsState<T>> {
  _OsCubit() : super(OsLoading<T>());

  Future<Either<Failure, T>> fetch();

  /// The copy saved on the device, or null. Shown while [fetch] runs.
  Future<T?> fetchSaved() async => null;

  int _run = 0;

  /// Shows the saved copy (a spinner only without one), then asks the server.
  /// When that fails the data stays and the failure is reported beside it;
  /// a [quiet] reload keeps what is shown and stays silent.
  Future<void> load({bool quiet = false}) async {
    final int run = ++_run;
    final bool keep = quiet && state is OsLoaded<T>;
    if (!keep) {
      final T? saved = await fetchSaved();
      if (isClosed || run != _run) return;
      emit(saved == null ? OsLoading<T>() : OsLoaded<T>(saved));
    }
    final Either<Failure, T> r = await fetch();
    if (isClosed || run != _run) return;
    final OsState<T> now = state;
    emit(r.fold(
      (Failure f) => now is OsLoaded<T> ? OsLoaded<T>(now.data, actionError: keep ? null : f) : OsFailed<T>(f),
      (T d) => OsLoaded<T>(d),
    ));
  }

  /// Runs [action]; on success reloads quietly, on failure keeps data + reports.
  Future<bool> act<R>(Future<Either<Failure, R>> Function() action, {bool reload = true}) async {
    final OsState<T> s = state;
    if (s is OsLoaded<T>) emit(OsLoaded<T>(s.data, busy: true));
    final Either<Failure, R> r = await action();
    if (isClosed) return false;
    return r.fold((f) {
      final OsState<T> now = state;
      if (now is OsLoaded<T>) emit(OsLoaded<T>(now.data, actionError: f));
      return false;
    }, (_) {
      if (reload) {
        unawaited(load(quiet: true));
      } else if (state case OsLoaded<T>(:final T data)) {
        emit(OsLoaded<T>(data));
      }
      return true;
    });
  }
}

typedef WorkspaceSnapshot = ({WorkspaceAccess access, TodayCounters today});

/// Who is signed in, in which role, with which modules — shapes the whole app.
class WorkspaceCubit extends _OsCubit<WorkspaceSnapshot> {
  WorkspaceCubit(this._access, this._today, {GetWorkspaceAccess? savedAccess, GetTodayCounters? savedToday})
      : _savedAccess = savedAccess,
        _savedToday = savedToday;
  final GetWorkspaceAccess? _savedAccess;
  final GetTodayCounters? _savedToday;
  final GetWorkspaceAccess _access;
  final GetTodayCounters _today;

  String? _businessId;

  /// Loads the workspace of [businessId]. Another business than before first
  /// shows the spinner for one frame, so every tab closes and none keeps the
  /// data of the business that was left.
  Future<void> loadFor(String? businessId) async {
    final bool switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    if (!switched) return load(quiet: true);
    _run++;
    emit(const OsLoading<WorkspaceSnapshot>());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!isClosed && businessId == _businessId) await load();
  }

  /// Forgets the person who signed out. An answer still on its way is dropped.
  void reset() {
    _run++;
    _businessId = null;
    emit(const OsLoading<WorkspaceSnapshot>());
  }

  @override
  Future<WorkspaceSnapshot?> fetchSaved() async {
    final GetWorkspaceAccess? access = _savedAccess;
    final GetTodayCounters? today = _savedToday;
    return access == null || today == null ? null : (await _both(access, today)).toNullable();
  }

  @override
  Future<Either<Failure, WorkspaceSnapshot>> fetch() => _both(_access, _today);

  static Future<Either<Failure, WorkspaceSnapshot>> _both(GetWorkspaceAccess access, GetTodayCounters today) async {
    final (Either<Failure, WorkspaceAccess> a, Either<Failure, TodayCounters> t) =
        await (access(const NoParams()), today(const NoParams())).wait;
    final WorkspaceAccess? acc = a.toNullable();
    if (acc == null) return left(a.getLeft().toNullable()!);
    // Today's counters are a bonus; access alone is enough to render.
    final WorkspaceSnapshot snap = (access: acc, today: t.getOrElse((_) => const TodayCounters(<String, int>{})));
    return right(snap);
  }
}

/// Deliveries; for couriers also shares live GPS every 20 s while one is on the way.
class DeliveriesCubit extends _OsCubit<List<Delivery>> {
  DeliveriesCubit(
    this._get,
    this._progress,
    this._ping,
    this._position,
    this._assign,
    this._getTeam, {
    GetDeliveries? saved,
    GetWorkspaceAccess? access,
  })  : _saved = saved,
        _access = access;
  final GetWorkspaceAccess? _access;

  /// May this person create deliveries and send couriers. Known after [fetch];
  /// a server that did not answer is asked again on the next load.
  bool? _canDispatch;
  bool get canDispatch => _canDispatch ?? _access == null;
  final GetDeliveries? _saved;
  final GetDeliveries _get;
  final UpdateDeliveryProgress _progress;
  final PingDeliveryLocation _ping;
  final GetCurrentPosition _position;
  final AssignCourier _assign;
  final GetTeam _getTeam;
  bool mine = false;
  bool active = true;
  bool _visible = true;
  Timer? _timer;

  /// userId → display name, populated after each successful [fetch].
  Map<String, String> _teamNames = <String, String>{};

  /// Returns the courier's display name when known, [fallback] otherwise.
  /// Never returns a raw user-id — only a localised label or the person's name.
  String courierLabel(String? id, String fallback) {
    if (id == null) return fallback;
    final String name = _teamNames[id] ?? '';
    return name.isNotEmpty ? name : fallback;
  }

  /// Shown only: location sharing starts from the server's answer in [fetch].
  @override
  Future<List<Delivery>?> fetchSaved() async => (await _saved?.call((mine: mine, active: active)))?.toNullable();

  @override
  Future<Either<Failure, List<Delivery>>> fetch() async {
    // Owner view: load team in parallel so we can show courier names.
    // Courier view: skip — couriers may not call GET /team.
    if (!mine) {
      final (
        Either<Failure, List<Delivery>> r,
        Either<Failure, List<TeamMember>> t,
        Either<Failure, WorkspaceAccess>? a,
      ) = await (
        _get((mine: mine, active: active)),
        // The board refreshes every few seconds; the team does not.
        _teamNames.isEmpty
            ? _getTeam(const NoParams())
            : Future<Either<Failure, List<TeamMember>>>.value(left(const UnknownFailure())),
        _canDispatch == null && _access != null
            ? _access(const NoParams())
            : Future<Either<Failure, WorkspaceAccess>?>.value(),
      ).wait;
      a?.map((WorkspaceAccess x) => _canDispatch = x.canWrite('deliveries') && x.role != WorkRole.courier);
      // Team failure is non-fatal: deliveries still show, names fall back.
      t.fold((_) {}, (members) {
        _teamNames = <String, String>{
          for (final TeamMember m in members) m.userId: m.name ?? m.email ?? '',
        };
      });
      r.map(_syncTracking);
      return r;
    }
    final Either<Failure, List<Delivery>> r = await _get((mine: mine, active: active));
    r.map(_syncTracking);
    return r;
  }

  void filter({bool? active}) {
    if (active != null) this.active = active;
    load();
  }

  /// The app is no longer on screen: no position is read or sent.
  void hidden() {
    _visible = false;
    _timer?.cancel();
  }

  /// Back on screen. Without a connection the known list decides if sharing goes on.
  Future<void> shown() async {
    if (_visible) return;
    _visible = true;
    await load(quiet: true);
    if (isClosed || !_visible || (_timer?.isActive ?? false)) return;
    if (state case OsLoaded<List<Delivery>>(:final List<Delivery> data)) _syncTracking(data);
  }

  /// The courier shares their position while a delivery is on the way; the
  /// dispatcher's board follows them. Looking at finished deliveries must not
  /// stop the sharing, so only the active list decides.
  void _syncTracking(List<Delivery> list) {
    if (!active) {
      if (!mine) _timer?.cancel();
      return;
    }
    _timer?.cancel();
    if (!_visible) return;
    if (!mine) {
      if (list.any((Delivery d) => d.onTheWay || d.status == 'assigned')) {
        _timer = Timer.periodic(const Duration(seconds: 15), (_) => load(quiet: true));
      }
      return;
    }
    final List<String> ids = list.where((d) => d.onTheWay).map((d) => d.id).toList();
    if (ids.isEmpty) return;
    Future<void> tick() async {
      final GeoPoint? at = await _position();
      if (at == null || !_visible || isClosed) return;
      for (final String id in ids) {
        await _ping((id: id, at: at));
      }
    }

    unawaited(tick());
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => tick());
  }

  Future<bool> progress(String id, String status, {String? note, double? cash}) async {
    // Only the courier's own position: the dispatcher's would move the
    // courier's pin to the office.
    final GeoPoint? at = mine ? await _position() : null;
    return act(() => _progress((id: id, status: status, note: note, at: at, cash: cash)));
  }

  Future<bool> assignCourier(String id, String? courierUserId) =>
      act(() => _assign((id: id, courierUserId: courierUserId)));

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

/// [week] is null when it could not be loaded: the day itself still shows.
typedef AttendanceData = ({AttendanceToday today, List<LeaveRequest> leave, List<AttendanceDay>? week});

class AttendanceCubit extends _OsCubit<AttendanceData> {
  AttendanceCubit(this._today, this._leave, this._in, this._out, this._request, this._decide, this._position,
      this._cancel, this._startBreak, this._endBreak, this._week);
  final StartBreak _startBreak;
  final EndBreak _endBreak;
  final GetMyWeek _week;
  final GetAttendanceToday _today;
  final GetLeave _leave;
  final ClockIn _in;
  final ClockOut _out;
  final RequestLeave _request;
  final DecideLeave _decide;
  final GetCurrentPosition _position;
  final CancelLeave _cancel;

  @override
  Future<Either<Failure, AttendanceData>> fetch() async {
    final (
      Either<Failure, AttendanceToday> t,
      Either<Failure, List<LeaveRequest>> l,
      Either<Failure, List<AttendanceDay>> w
    ) = await (_today(const NoParams()), _leave(const NoParams()), _week(DateTime.now())).wait;
    return t.flatMap((AttendanceToday today) =>
        l.map((List<LeaveRequest> leave) => (today: today, leave: leave, week: w.toNullable())));
  }

  /// Both wait for the server's fresh day, so the screen always shows the break it knows.
  Future<bool> startBreak(BreakKind kind) => _breakAction(() => _startBreak(kind));
  Future<bool> endBreak() => _breakAction(() => _endBreak(const NoParams()));

  Future<bool> _breakAction(Future<Either<Failure, Unit>> Function() action) async {
    if (state case OsLoaded<AttendanceData>(busy: true)) return false;
    final bool ok = await act(action);
    // Refused: another device may have changed the day.
    if (!ok && !isClosed) unawaited(load(quiet: true));
    return ok;
  }

  /// [located] is false when the device gave no position (the server refuses a
  /// check-in at a geofenced workplace and says why).
  /// Off site ([remote]) needs no location, so none is read.
  Future<({bool ok, bool located})> clockIn({bool? remote}) async {
    final GeoPoint? at = remote == true ? null : await _position();
    final bool ok = await act(() => _in((at: at, remote: remote)));
    return (ok: ok, located: at != null);
  }

  Future<bool> clockOut() => act(() => _out(const NoParams()));
  Future<bool> requestLeave(String kind, DateTime start, DateTime end, String? reason) =>
      act(() => _request((kind: kind, start: start, end: end, reason: reason)));
  Future<bool> decide(String id, bool approve) => act(() => _decide((id: id, approve: approve)));
  Future<bool> cancel(String id) => act(() => _cancel(id));
}

/// "My HR": the signed-in person's profile, documents and goals.
class MyHrCubit extends _OsCubit<MyHr> {
  MyHrCubit(this._get, this._docUrl, this._progress);
  final GetMyHr _get;
  final GetHrDocumentUrl _docUrl;
  final UpdateGoalProgress _progress;

  @override
  Future<Either<Failure, MyHr>> fetch() => _get(const NoParams());

  /// Returns a short-lived URL, or null (the failure is shown as a snackbar).
  Future<String?> documentUrl(String id) async {
    String? url;
    await act(() async {
      final Either<Failure, String> r = await _docUrl(id);
      return r.map((u) {
        url = u;
        return unit;
      });
    }, reload: false);
    return url;
  }

  Future<bool> setProgress(String id, int progress) => act(() => _progress((id: id, progress: progress)));
}
