import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../core/api/backend_api_client.dart';
import '../../core/business/business_context.dart';
import '../../core/cache/snapshot_store.dart';
import '../orders/domain/usecases/order_usecases.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/datasources/inbox_live_data_source.dart';
import 'data/datasources/inbox_remote_data_source.dart';
import 'data/repositories/chat_draft_repository_impl.dart';
import 'data/repositories/inbox_repository_impl.dart';
import 'domain/repositories/chat_draft_repository.dart';
import 'domain/repositories/inbox_repository.dart';
import 'domain/usecases/chat_drafts.dart';
import 'domain/usecases/inbox_usecases.dart';
import 'presentation/cubit/inbox_cubits.dart';

void registerSocial(GetIt getIt) {
  getIt.registerLazySingleton<InboxRepository>(() => InboxRepositoryImpl(
        InboxRemoteDataSource(getIt<BackendApiClient>()),
        InboxLiveDataSource(() => getIt<SupabaseClient>(), () => getIt<BusinessContextCubit>().businessId),
      ));
  getIt.registerLazySingleton<ChatDraftRepository>(() => ChatDraftRepositoryImpl(getIt<SnapshotStore>()));
  registerInboxUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerInboxUseCases(GetIt getIt) {
  InboxRepository repo() => getIt<InboxRepository>();
  getIt
    ..registerLazySingleton(() => GetInboxSetup(repo()))
    ..registerLazySingleton(() => GetChats(repo()))
    ..registerLazySingleton(() => ChatDrafts(getIt<ChatDraftRepository>()))
    ..registerLazySingleton(() => GetChatPhotos(repo()))
    ..registerLazySingleton(() => GetChatThread(repo()))
    ..registerLazySingleton(() => MarkChatRead(repo()))
    ..registerLazySingleton(() => SendToCustomer(repo()))
    ..registerLazySingleton(() => SuggestReply(repo()))
    ..registerLazySingleton(() => HideChatMessage(repo()))
    ..registerLazySingleton(() => ManageChat(repo()))
    ..registerLazySingleton(() => GetChatOrders(repo()))
    ..registerLazySingleton(() => OrderFromCart(getIt<CreateOrder>()))
    ..registerLazySingleton(() => GetSavedReplies(repo()))
    ..registerLazySingleton(() => GetChatTemplates(repo()))
    ..registerLazySingleton(() => WatchInbox(repo()))
    ..registerFactory(() =>
        InboxCubit(getIt<GetInboxSetup>(), getIt<GetChats>(), getIt<GetChatPhotos>(), getIt<GetWorkspaceAccess>()))
    ..registerFactoryParam<ThreadCubit, String, void>((String id, _) => ThreadCubit(
        getIt<GetChatThread>(), getIt<MarkChatRead>(), getIt<GetInboxSetup>(), getIt<GetWorkspaceAccess>(), id));
}
