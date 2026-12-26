import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/datasources/proposal_remote_data_source.dart';
import 'data/repositories/proposal_repository_impl.dart';
import 'domain/repositories/proposal_repository.dart';
import 'domain/usecases/proposal_usecases.dart';
import 'presentation/cubit/proposal_cubits.dart';

void registerProposals(GetIt getIt) {
  getIt.registerLazySingleton<ProposalRepository>(
      () => ProposalRepositoryImpl(ProposalRemoteDataSource(getIt<BackendApiClient>())));
  registerProposalUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerProposalUseCases(GetIt getIt) {
  ProposalRepository repo() => getIt<ProposalRepository>();
  getIt
    ..registerLazySingleton(() => GetProposals(repo()))
    ..registerLazySingleton(() => GetProposal(repo()))
    ..registerLazySingleton(() => SaveProposal(repo()))
    ..registerLazySingleton(() => MoveProposal(repo()))
    ..registerLazySingleton(() => InvoiceProposal(repo()))
    ..registerLazySingleton(() => DeleteProposal(repo()))
    ..registerFactory(() => ProposalsCubit(getIt<GetProposals>(), getIt<GetWorkspaceAccess>()))
    ..registerFactoryParam<ProposalCubit, String, void>(
        (String id, _) => ProposalCubit(getIt<GetProposal>(), getIt<GetWorkspaceAccess>(), id));
}
