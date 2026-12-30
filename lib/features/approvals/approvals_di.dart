import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../ai_chat/domain/usecases/confirm_proposal.dart';
import '../ai_chat/domain/usecases/reject_proposal.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/waiting_remote_data_source.dart';
import 'data/waiting_repository_impl.dart';
import 'domain/repositories/waiting_repository.dart';
import 'domain/usecases/waiting_usecases.dart';
import 'presentation/cubit/waiting_cubit.dart';

void registerApprovals(GetIt getIt) {
  getIt
    ..registerLazySingleton<WaitingRepository>(
        () => WaitingRepositoryImpl(WaitingRemoteDataSource(getIt<BackendApiClient>())))
    ..registerLazySingleton(() => GetPendingLeave(getIt()))
    ..registerLazySingleton(() => GetWaitingCards(getIt<WaitingRepository>(), getIt<GetPendingLeave>()))
    ..registerLazySingleton(() => AnswerWaitingCard(
        getIt<WaitingRepository>(), getIt<ConfirmProposal>(), getIt<RejectProposal>(), getIt<DecideLeave>()))
    ..registerFactory(() => WaitingCubit(getIt<GetWaitingCards>(), getIt<AnswerWaitingCard>()));
}
