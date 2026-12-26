import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../auth/domain/repositories/auth_repository.dart';
import '../auth/domain/usecases/manage_sign_in.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/settings_repositories_impl.dart';
import 'domain/settings_repositories.dart';
import 'domain/settings_usecases.dart';
import 'presentation/cubit/checklists_cubit.dart';
import 'presentation/cubit/knowledge_cubit.dart';
import 'presentation/cubit/security_cubit.dart';

void registerSettings(GetIt getIt) {
  getIt
    ..registerLazySingleton<KnowledgeRepository>(() => KnowledgeRepositoryImpl(getIt<BackendApiClient>()))
    ..registerLazySingleton<ChecklistRepository>(() => ChecklistRepositoryImpl(getIt<BackendApiClient>()));
  registerSettingsCubits(getIt);
}

/// Everything above the repositories; tests register their own first.
void registerSettingsCubits(GetIt getIt) {
  KnowledgeRepository brain() => getIt<KnowledgeRepository>();
  ChecklistRepository lists() => getIt<ChecklistRepository>();
  AuthRepository auth() => getIt<AuthRepository>();
  getIt
    ..registerFactory<KnowledgeCubit>(() => KnowledgeCubit(
          getIt<GetWorkspaceAccess>(),
          GetAiKnowledge(brain()),
          GetAiBrief(brain()),
          SaveAiBrief(brain()),
          LearnWebsite(brain()),
          AddKnowledgeNote(brain()),
          RemoveKnowledgeItem(brain()),
        ))
    ..registerFactory<ChecklistsCubit>(() => ChecklistsCubit(
          getIt<GetWorkspaceAccess>(),
          GetChecklists(lists()),
          SaveChecklist(lists()),
          SwitchChecklist(lists()),
          DeleteChecklist(lists()),
          AddSuggestedChecklists(lists()),
        ))
    ..registerFactory<SecurityCubit>(
        () => SecurityCubit(ChangePassword(auth()), SignOutOthers(auth()), LinkGoogle(auth()), UnlinkGoogle(auth())));
}
