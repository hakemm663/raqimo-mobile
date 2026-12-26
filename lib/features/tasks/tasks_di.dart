import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/api/saved_copy_client.dart';
import '../workspace/data/workspace_remote_data_source.dart';
import '../workspace/data/workspace_repository_impl.dart';
import '../workspace/domain/usecases/workspace_usecases.dart' show GetWorkspaceAccess;
import 'data/task_comment_remote_data_source.dart';
import 'data/task_comment_repository_impl.dart';
import 'data/task_move_remote_data_source.dart';
import 'data/task_move_repository_impl.dart';
import 'data/work_task_remote_data_source.dart';
import 'data/work_task_repository_impl.dart';
import 'domain/repositories/task_comment_repository.dart';
import 'domain/repositories/task_move_repository.dart';
import 'domain/repositories/work_task_repository.dart';
import 'domain/usecases/task_comment_usecases.dart';
import 'domain/usecases/task_move_usecase.dart';
import 'domain/usecases/work_task_usecases.dart';
import 'presentation/cubit/task_comment_cubit.dart';
import 'presentation/cubit/task_detail_cubit.dart';
import 'presentation/cubit/tasks_list_cubit.dart';

/// Registers the Tasks feature: the list + detail screens, comments and the
/// board move. SetTaskStatus/CreateTask (workspace) stay as they are; the
/// screens here use the richer WorkTask* use cases below.
/// Call this once from your DI setup.
void registerTasks(GetIt getIt) {
  getIt
    // comments
    ..registerLazySingleton<TaskCommentRemoteDataSource>(
        () => TaskCommentRemoteDataSource(getIt()))
    ..registerLazySingleton<TaskCommentRepository>(
        () => TaskCommentRepositoryImpl(getIt()))
    ..registerLazySingleton<GetTaskComments>(() => GetTaskComments(getIt()))
    ..registerLazySingleton<AddTaskComment>(() => AddTaskComment(getIt()))
    ..registerLazySingleton<UpdateTaskComment>(() => UpdateTaskComment(getIt()))
    ..registerLazySingleton<DeleteTaskComment>(() => DeleteTaskComment(getIt()))
    ..registerFactory<TaskCommentCubit>(
        () => TaskCommentCubit(getIt(), getIt(), getIt(), getIt()))
    // move (Kanban reorder)
    ..registerLazySingleton<TaskMoveRemoteDataSource>(
        () => TaskMoveRemoteDataSource(getIt()))
    ..registerLazySingleton<TaskMoveRepository>(
        () => TaskMoveRepositoryImpl(getIt()))
    ..registerLazySingleton<MoveTask>(() => MoveTask(getIt()))
    // tasks: list, detail, projects, workload, attachments
    ..registerLazySingleton<WorkTaskRemoteDataSource>(
        () => WorkTaskRemoteDataSource(getIt()))
    ..registerLazySingleton<WorkTaskRepository>(
        () => WorkTaskRepositoryImpl(getIt()))
    ..registerLazySingleton<GetWorkTasks>(() => GetWorkTasks(getIt()))
    ..registerLazySingleton<GetTaskProjects>(() => GetTaskProjects(getIt()))
    ..registerLazySingleton<GetWorkload>(() => GetWorkload(getIt()))
    ..registerLazySingleton<GetTaskDetail>(() => GetTaskDetail(getIt()))
    ..registerLazySingleton<CreateWorkTask>(() => CreateWorkTask(getIt()))
    ..registerLazySingleton<UpdateWorkTask>(() => UpdateWorkTask(getIt()))
    ..registerLazySingleton<DeleteWorkTask>(() => DeleteWorkTask(getIt()))
    ..registerLazySingleton<GetTaskAttachments>(() => GetTaskAttachments(getIt()))
    ..registerLazySingleton<GetTaskAttachmentUrl>(() => GetTaskAttachmentUrl(getIt()))
    ..registerFactory<TasksListCubit>(() => TasksListCubit(
          getIt<GetWorkspaceAccess>(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          savedAccess: GetWorkspaceAccess(
              WorkspaceRepositoryImpl(WorkspaceRemoteDataSource(getIt<SavedCopyClient>()))),
          savedTasks: GetWorkTasks(
              WorkTaskRepositoryImpl(WorkTaskRemoteDataSource(getIt<SavedCopyClient>()))),
        ))
    ..registerFactory<TaskDetailCubit>(() => TaskDetailCubit(
          getIt<GetWorkspaceAccess>(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          currentUserId: getIt<SupabaseClient>().auth.currentUser?.id,
        ));
}
