import 'package:get_it/get_it.dart';
import 'data/project_remote_data_source.dart';
import 'data/project_repository_impl.dart';
import 'domain/repositories/project_repository.dart';
import 'domain/usecases/project_usecases.dart';
import 'presentation/cubit/project_cubits.dart';

/// Call once from your DI setup (lead adds the call to injection.dart).
void registerProjects(GetIt getIt) {
  getIt
    ..registerLazySingleton<ProjectRemoteDataSource>(
        () => ProjectRemoteDataSource(getIt()))
    ..registerLazySingleton<ProjectRepository>(
        () => ProjectRepositoryImpl(getIt()))
    ..registerLazySingleton<GetProjects>(() => GetProjects(getIt()))
    ..registerLazySingleton<GetProjectDetail>(() => GetProjectDetail(getIt()))
    ..registerLazySingleton<GetWorkCalendar>(() => GetWorkCalendar(getIt()))
    ..registerFactory<ProjectsCubit>(() => ProjectsCubit(getIt()))
    ..registerFactory<ProjectDetailCubit>(() => ProjectDetailCubit(getIt()))
    ..registerFactory<CalendarCubit>(() => CalendarCubit(getIt()));
}
