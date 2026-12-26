import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart' show WorkTask, WorkspaceAccess;
import '../../../workspace/domain/usecases/workspace_usecases.dart' show GetWorkspaceAccess;
import '../../../workspace/presentation/cubit/workspace_cubits.dart' show OsState, OsLoading, OsLoaded, OsFailed;
import '../../domain/entities/task.dart';
import '../../domain/usecases/work_task_usecases.dart';

/// Everything the Tasks list shows: who the viewer is (to gate Team view and
/// writing), their tasks, the projects (for the filter and the create sheet)
/// and — in Team view — the week's workload. Search and the project filter are
/// applied in the UI over [TasksData.tasks]; grouping is a pure domain function.
typedef TasksData = ({
  WorkspaceAccess access,
  List<WorkTask> tasks,
  List<TaskProject> projects,
  Workload? workload,
});

class TasksListCubit extends Cubit<OsState<TasksData>> {
  TasksListCubit(
    this._access,
    this._tasks,
    this._projects,
    this._workload,
    this._create,
    this._update, {
    GetWorkspaceAccess? savedAccess,
    GetWorkTasks? savedTasks,
  })  : _savedAccess = savedAccess,
        _savedTasks = savedTasks,
        super(const OsLoading<TasksData>());

  final GetWorkspaceAccess _access;
  final GetWorkTasks _tasks;
  final GetTaskProjects _projects;
  final GetWorkload _workload;
  final CreateWorkTask _create;
  final UpdateWorkTask _update;
  final GetWorkspaceAccess? _savedAccess;
  final GetWorkTasks? _savedTasks;

  /// Mine (the caller's tasks) vs Team (everyone — managers only).
  bool mine = true;
  int _run = 0;

  Future<Either<Failure, TasksData>> _fetch() async {
    final Either<Failure, WorkspaceAccess> a = await _access(const NoParams());
    final WorkspaceAccess? access = a.toNullable();
    if (access == null) return left(a.getLeft().toNullable()!);
    final bool team = !mine && access.isManager;
    final (Either<Failure, List<WorkTask>> t, Either<Failure, List<TaskProject>> p, Either<Failure, Workload> w) =
        await (
      _tasks(team ? false : true),
      _projects(const NoParams()),
      access.isManager
          ? _workload(const NoParams())
          : Future<Either<Failure, Workload>>.value(left(const CacheFailure())),
    ).wait;
    // Tasks are the spine; projects and workload are a bonus and never fail the page.
    return t.map((List<WorkTask> tasks) => (
          access: access,
          tasks: tasks,
          projects: p.getOrElse((_) => const <TaskProject>[]),
          // Also names the people a manager can give a task to.
          workload: w.toNullable(),
        ));
  }

  /// The copy saved on the device, or null: shown at once, and all there is offline.
  Future<TasksData?> _fetchSaved() async {
    final WorkspaceAccess? access = (await _savedAccess?.call(const NoParams()))?.toNullable();
    if (access == null) return null;
    final List<WorkTask>? tasks = (await _savedTasks?.call(mine || !access.isManager))?.toNullable();
    if (tasks == null) return null;
    return (access: access, tasks: tasks, projects: const <TaskProject>[], workload: null);
  }

  Future<void> load({bool quiet = false}) async {
    final int run = ++_run;
    if (!(quiet && state is OsLoaded<TasksData>)) {
      final TasksData? saved = await _fetchSaved();
      if (isClosed || run != _run) return;
      emit(saved == null ? const OsLoading<TasksData>() : OsLoaded<TasksData>(saved));
    }
    final Either<Failure, TasksData> r = await _fetch();
    if (isClosed || run != _run) return;
    final OsState<TasksData> now = state;
    emit(r.fold(
      (Failure f) => now is OsLoaded<TasksData>
          ? OsLoaded<TasksData>(now.data, actionError: quiet ? null : f)
          : OsFailed<TasksData>(f),
      (TasksData d) => OsLoaded<TasksData>(d),
    ));
  }

  void setMine(bool value) {
    if (mine == value) return;
    mine = value;
    load();
  }

  Future<bool> _act(Future<Either<Failure, Object>> Function() action) async {
    final OsState<TasksData> s = state;
    if (s is OsLoaded<TasksData>) emit(OsLoaded<TasksData>(s.data, busy: true));
    final Either<Failure, Object> r = await action();
    if (isClosed) return false;
    return r.fold((Failure f) {
      final OsState<TasksData> now = state;
      if (now is OsLoaded<TasksData>) emit(OsLoaded<TasksData>(now.data, actionError: f));
      return false;
    }, (_) {
      unawaited(load(quiet: true));
      return true;
    });
  }

  Future<bool> create(CreateTaskParams params) => _act(() => _create(params));

  /// Finish a task, or re-open it (Undo); always re-reads the server's answer.
  Future<bool> setStatus(String id, String status) => _act(() => _update((
        id: id,
        title: null,
        description: null,
        status: status,
        priority: null,
        projectId: null,
        assigneeUserId: null,
        dueDate: null
      )));
}
