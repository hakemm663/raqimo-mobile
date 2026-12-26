import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/task_comment.dart';
import '../../domain/usecases/task_comment_usecases.dart';

// ---------------------------------------------------------------------------
// Sealed state
// ---------------------------------------------------------------------------

sealed class TaskCommentState {
  const TaskCommentState();
}

final class TaskCommentLoading extends TaskCommentState {
  const TaskCommentLoading();
}

final class TaskCommentLoaded extends TaskCommentState {
  const TaskCommentLoaded(this.comments, {this.busy = false, this.actionError});
  final List<TaskComment> comments;
  final bool busy;
  final Failure? actionError;
}

final class TaskCommentEmpty extends TaskCommentState {
  const TaskCommentEmpty();
}

final class TaskCommentFailed extends TaskCommentState {
  const TaskCommentFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Cubit
// ---------------------------------------------------------------------------

class TaskCommentCubit extends Cubit<TaskCommentState> {
  TaskCommentCubit(this._get, this._add, this._edit, this._delete)
      : super(const TaskCommentLoading());
  final GetTaskComments _get;
  final AddTaskComment _add;
  final UpdateTaskComment _edit;
  final DeleteTaskComment _delete;
  String? _taskId;

  Future<void> load(String taskId) async {
    _taskId = taskId;
    emit(const TaskCommentLoading());
    final Either<Failure, List<TaskComment>> r = await _get(taskId);
    if (isClosed) return;
    emit(r.fold(
      TaskCommentFailed.new,
      (list) => list.isEmpty ? const TaskCommentEmpty() : TaskCommentLoaded(list),
    ));
  }

  Future<bool> add(
    String body, {
    String? parentCommentId,
    List<String> mentions = const <String>[],
  }) async {
    final String? id = _taskId;
    if (id == null) return false;
    final TaskCommentState s = state;
    if (s is TaskCommentLoaded && s.busy) return false; // ignore double submit
    if (s is TaskCommentLoaded) emit(TaskCommentLoaded(s.comments, busy: true));
    final Either<Failure, TaskComment> r = await _add((
      taskId: id,
      body: body,
      parentCommentId: parentCommentId,
      mentions: mentions,
    ));
    if (isClosed) return false;
    return r.fold((f) {
      final TaskCommentState now = state;
      if (now is TaskCommentLoaded) {
        emit(TaskCommentLoaded(now.comments, actionError: f));
      } else {
        emit(TaskCommentFailed(f));
      }
      return false;
    }, (comment) {
      final TaskCommentState now = state;
      final List<TaskComment> current =
          now is TaskCommentLoaded ? now.comments : const <TaskComment>[];
      emit(TaskCommentLoaded(<TaskComment>[...current, comment]));
      return true;
    });
  }

  Future<bool> edit(String commentId, String body) async {
    final TaskCommentState s = state;
    if (s is TaskCommentLoaded && s.busy) return false;
    if (s is TaskCommentLoaded) emit(TaskCommentLoaded(s.comments, busy: true));
    final Either<Failure, TaskComment> r = await _edit((commentId: commentId, body: body));
    if (isClosed) return false;
    return r.fold((f) {
      final TaskCommentState now = state;
      if (now is TaskCommentLoaded) emit(TaskCommentLoaded(now.comments, actionError: f));
      return false;
    }, (TaskComment updated) {
      final TaskCommentState now = state;
      if (now is TaskCommentLoaded) {
        emit(TaskCommentLoaded(<TaskComment>[
          for (final TaskComment c in now.comments)
            if (c.id == commentId) updated else c,
        ]));
      }
      return true;
    });
  }

  Future<bool> delete(String commentId) async {
    final TaskCommentState s = state;
    if (s is TaskCommentLoaded && s.busy) return false;
    if (s is TaskCommentLoaded) emit(TaskCommentLoaded(s.comments, busy: true));
    final Either<Failure, Unit> r = await _delete(commentId);
    if (isClosed) return false;
    return r.fold((f) {
      final TaskCommentState now = state;
      if (now is TaskCommentLoaded) {
        emit(TaskCommentLoaded(now.comments, actionError: f));
      }
      return false;
    }, (_) {
      final TaskCommentState now = state;
      if (now is TaskCommentLoaded) {
        final List<TaskComment> updated =
            now.comments.where((c) => c.id != commentId).toList();
        emit(updated.isEmpty
            ? const TaskCommentEmpty()
            : TaskCommentLoaded(updated));
      }
      return true;
    });
  }
}
