import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import 'data/workflow_remote_data_source.dart';
import 'data/workflow_repository_impl.dart';
import 'domain/repositories/workflow_repository.dart';
import 'domain/usecases/workflow_usecases.dart';
import 'presentation/cubit/workflow_cubits.dart';

void registerWorkflows(GetIt getIt) {
  getIt
    ..registerLazySingleton<WorkflowRepository>(
        () => WorkflowRepositoryImpl(WorkflowRemoteDataSource(getIt<BackendApiClient>())))
    ..registerLazySingleton(() => GetWorkflows(getIt()))
    ..registerLazySingleton(() => ChangeWorkflow(getIt()))
    ..registerLazySingleton(() => StopWorkflows(getIt()))
    ..registerLazySingleton(() => GetFlowRuns(getIt()))
    ..registerLazySingleton(() => GetFlowRun(getIt()))
    ..registerFactory(() => WorkflowsCubit(getIt(), getIt(), getIt(), getIt()))
    ..registerFactory(() => FlowRunsCubit(getIt(), getIt()))
    ..registerFactoryParam<FlowRunCubit, String, void>((String id, _) => FlowRunCubit(getIt(), getIt(), id));
}
