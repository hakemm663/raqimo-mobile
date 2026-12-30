import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../../core/api/saved_copy_client.dart';
import 'data/live_remote_data_source.dart';
import 'data/live_repository_impl.dart';
import 'domain/usecases/get_live_view.dart';
import 'presentation/cubit/live_cubit.dart';

void registerLive(GetIt getIt) {
  GetLiveView from(BackendApiClient client) => GetLiveView(LiveRepositoryImpl(LiveRemoteDataSource(client)));
  getIt.registerFactory(
      () => LiveCubit(getIt(), from(getIt<BackendApiClient>()), saved: from(getIt<SavedCopyClient>())));
}
