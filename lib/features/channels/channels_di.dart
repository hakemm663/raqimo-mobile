import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import 'data/channels_remote_data_source.dart';
import 'data/channels_repository_impl.dart';
import 'domain/channels_repository.dart';
import 'domain/channels_usecases.dart';
import 'presentation/cubit/channels_cubits.dart';

void registerChannels(GetIt getIt) {
  getIt.registerLazySingleton<ChannelsRepository>(
      () => ChannelsRepositoryImpl(ChannelsRemoteDataSource(getIt<BackendApiClient>())));
  registerChannelUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerChannelUseCases(GetIt getIt) => getIt
  ..registerLazySingleton(() => GetChannels(getIt()))
  ..registerLazySingleton(() => SetChannelAi(getIt()))
  ..registerLazySingleton(() => FirstQuestionsOf(getIt()))
  ..registerLazySingleton(() => CatalogueOf(getIt()))
  ..registerLazySingleton(() => GetAds(getIt()))
  ..registerFactory(() => ChannelsCubit(getIt(), getIt()))
  ..registerFactory(() => AdsCubit(getIt(), getIt()));
