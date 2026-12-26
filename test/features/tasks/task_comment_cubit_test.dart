import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/tasks/domain/entities/task_comment.dart';
import 'package:raqimo/features/tasks/domain/repositories/task_comment_repository.dart';
import 'package:raqimo/features/tasks/domain/usecases/task_comment_usecases.dart';
import 'package:raqimo/features/tasks/presentation/cubit/task_comment_cubit.dart';

// ---------------------------------------------------------------------------
// Hand-made fake repository
// ---------------------------------------------------------------------------

class _FakeCommentRepo implements TaskCommentRepository {
  List<TaskComment>? commentsResult;
  Failure? commentsFailure;
  TaskComment? addResult;
  Failure? addFailure;
  Failure? deleteFailure;
  TaskComment? updateResult;
  Failure? updateFailure;

  @override
  Future<Either<Failure, List<TaskComment>>> comments(String taskId) async =>
      commentsFailure != null
          ? left(commentsFailure!)
          : right(commentsResult ?? <TaskComment>[]);

  @override
  Future<Either<Failure, TaskComment>> addComment(
    String taskId, {
    required String body,
    String? parentCommentId,
    List<String> mentions = const <String>[],
  }) async =>
      addFailure != null ? left(addFailure!) : right(addResult!);

  @override
  Future<Either<Failure, TaskComment>> updateComment(String commentId, {required String body}) async =>
      updateFailure != null ? left(updateFailure!) : right(updateResult!);

  @override
  Future<Either<Failure, Unit>> deleteComment(String commentId) async =>
      deleteFailure != null ? left(deleteFailure!) : right(unit);
}

TaskComment _c(String id) => TaskComment(
      id: id,
      body: 'Comment $id',
      authorId: 'u1',
      createdAt: DateTime(2026, 12, 24),
    );

void main() {
  group('TaskCommentCubit.load', () {
    test('emits TaskCommentLoaded on success', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo()
        ..commentsResult = <TaskComment>[_c('1'), _c('2')];
      final TaskCommentCubit cubit = TaskCommentCubit(
          GetTaskComments(repo), AddTaskComment(repo), UpdateTaskComment(repo), DeleteTaskComment(repo));
      await cubit.load('task-1');
      expect(cubit.state, isA<TaskCommentLoaded>());
      expect((cubit.state as TaskCommentLoaded).comments.length, 2);
      await cubit.close();
    });

    test('emits TaskCommentEmpty when list is empty', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo()
        ..commentsResult = <TaskComment>[];
      final TaskCommentCubit cubit = TaskCommentCubit(
          GetTaskComments(repo), AddTaskComment(repo), UpdateTaskComment(repo), DeleteTaskComment(repo));
      await cubit.load('task-1');
      expect(cubit.state, isA<TaskCommentEmpty>());
      await cubit.close();
    });

    test('emits TaskCommentFailed on error', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo()
        ..commentsFailure = const NetworkFailure();
      final TaskCommentCubit cubit = TaskCommentCubit(
          GetTaskComments(repo), AddTaskComment(repo), UpdateTaskComment(repo), DeleteTaskComment(repo));
      await cubit.load('task-1');
      expect(cubit.state, isA<TaskCommentFailed>());
      await cubit.close();
    });
  });

  group('TaskCommentCubit.add', () {
    test('appends new comment and returns true', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo()
        ..commentsResult = <TaskComment>[_c('1')]
        ..addResult = _c('2');
      final TaskCommentCubit cubit = TaskCommentCubit(
          GetTaskComments(repo), AddTaskComment(repo), UpdateTaskComment(repo), DeleteTaskComment(repo));
      await cubit.load('task-1');
      final bool ok = await cubit.add('Hello');
      expect(ok, isTrue);
      expect((cubit.state as TaskCommentLoaded).comments.length, 2);
      await cubit.close();
    });

    test('returns false and reports actionError on failure', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo()
        ..commentsResult = <TaskComment>[_c('1')]
        ..addFailure = const ServerFailure();
      final TaskCommentCubit cubit = TaskCommentCubit(
          GetTaskComments(repo), AddTaskComment(repo), UpdateTaskComment(repo), DeleteTaskComment(repo));
      await cubit.load('task-1');
      final bool ok = await cubit.add('Hello');
      expect(ok, isFalse);
      expect((cubit.state as TaskCommentLoaded).actionError, isNotNull);
      await cubit.close();
    });
  });

  group('AddTaskComment use case validation', () {
    test('returns ValidationFailure for empty body', () async {
      final _FakeCommentRepo repo = _FakeCommentRepo();
      final AddTaskComment uc = AddTaskComment(repo);
      final Either<Failure, TaskComment> r = await uc((
        taskId: 't1',
        body: '   ',
        parentCommentId: null,
        mentions: <String>[],
      ));
      expect(r.isLeft(), isTrue);
      expect((r as Left).value, isA<ValidationFailure>());
    });
  });
}
