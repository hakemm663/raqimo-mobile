import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart' show WorkspaceAccess;
import '../../../workspace/domain/usecases/workspace_usecases.dart' show GetWorkspaceAccess;
import '../../../workspace/presentation/cubit/workspace_cubits.dart' show OsState, OsLoading, OsLoaded, OsFailed;
import '../../domain/entities/task.dart';
import '../../domain/usecases/work_task_usecases.dart';

/// One task, its attachments, who is viewing (to gate edit/delete) and — for a
/// manager — the team's names, so an assignee shows as a person, not an id.
typedef TaskDetailData = ({
  TaskDetail task,
  List<TaskAttachment> attachments,
  WorkspaceAccess access,
  Workload? workload,
});

class TaskDetailCubit extends Cubit<OsState<TaskDetailData>> {
  TaskDetailCubit(
    this._access,
    this._get,
    this._attachments,
    this._workload,
    this._update,
    this._delete,
    this._attachmentUrl, {
    this.currentUserId,
  }) : super(const OsLoading<TaskDetailData>());

  /// The signed-in user's id, to mark which comments are the viewer's own.
  final String? currentUserId;

  final GetWorkspaceAccess _access;
  final GetTaskDetail _get;
  final GetTaskAttachments _attachments;
  final GetWorkload _workload;
  final UpdateWorkTask _update;
  final DeleteWorkTask _delete;
  final GetTaskAttachmentUrl _attachmentUrl;

  late String _taskId;
  int _run = 0;

  Future<Either<Failure, TaskDetailData>> _fetch() async {
    final Either<Failure, WorkspaceAccess> a = await _access(const NoParams());
    final WorkspaceAccess? access = a.toNullable();
    if (access == null) return left(a.getLeft().toNullable()!);
    final (Either<Failure, TaskDetail> t, Either<Failure, List<TaskAttachment>> at, Either<Failure, Workload> w) =
        await (
      _get(_taskId),
      _attachments(_taskId),
      access.isManager
          ? _workload(const NoParams())
          : Future<Either<Failure, Workload>>.value(left(const CacheFailure())),
    ).wait;
    return t.map((TaskDetail task) => (
          task: task,
          attachments: at.getOrElse((_) => const <TaskAttachment>[]),
          access: access,
          workload: access.isManager ? w.toNullable() : null,
        ));
  }

  /// Asks again for the task this page was opened with.
  Future<void> retry() => load(_taskId);

  Future<void> load(String taskId, {bool quiet = false}) async {
    _taskId = taskId;
    final int run = ++_run;
    if (!(quiet && state is OsLoaded<TaskDetailData>)) {
      emit(const OsLoading<TaskDetailData>());
    }
    final Either<Failure, TaskDetailData> r = await _fetch();
    if (isClosed || run != _run) return;
    final OsState<TaskDetailData> now = state;
    emit(r.fold(
      (Failure f) => now is OsLoaded<TaskDetailData>
          ? OsLoaded<TaskDetailData>(now.data, actionError: quiet ? null : f)
          : OsFailed<TaskDetailData>(f),
      (TaskDetailData d) => OsLoaded<TaskDetailData>(d),
    ));
  }

  Future<bool> _act(Future<Either<Failure, Object>> Function() action, {bool reload = true}) async {
    final OsState<TaskDetailData> s = state;
    if (s is OsLoaded<TaskDetailData>) emit(OsLoaded<TaskDetailData>(s.data, busy: true));
    final Either<Failure, Object> r = await action();
    if (isClosed) return false;
    return r.fold((Failure f) {
      final OsState<TaskDetailData> now = state;
      if (now is OsLoaded<TaskDetailData>) emit(OsLoaded<TaskDetailData>(now.data, actionError: f));
      return false;
    }, (_) {
      if (reload) {
        unawaited(load(_taskId, quiet: true));
      } else if (state case OsLoaded<TaskDetailData>(:final TaskDetailData data)) {
        emit(OsLoaded<TaskDetailData>(data));
      }
      return true;
    });
  }

  Future<bool> update({
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  }) =>
      _act(() => _update((
            id: _taskId,
            title: title,
            description: description,
            status: status,
            priority: priority,
            projectId: projectId,
            assigneeUserId: assigneeUserId,
            dueDate: dueDate,
          )));

  Future<bool> delete() => _act(() => _delete(_taskId), reload: false);

  /// A short-lived link to open an attachment, or null (the failure shows as a
  /// snackbar).
  Future<String?> attachmentUrl(String id) async {
    String? url;
    await _act(() async {
      final Either<Failure, String> r = await _attachmentUrl(id);
      return r.map((String u) => url = u);
    }, reload: false);
    return url;
  }
}
