import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../products/domain/usecases/product_usecases.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/datasources/stock_remote_data_source.dart';
import 'data/repositories/stock_repository_impl.dart';
import 'domain/repositories/stock_repository.dart';
import 'domain/usecases/stock_usecases.dart';
import 'presentation/cubit/stock_cubit.dart';
import 'presentation/cubit/stock_movements_cubit.dart';

void registerStock(GetIt getIt) {
  getIt
    ..registerLazySingleton<StockRepository>(
        () => StockRepositoryImpl(StockRemoteDataSource(getIt<BackendApiClient>())))
    ..registerLazySingleton(() => GetStockMovements(getIt<StockRepository>()))
    ..registerLazySingleton(() => RecordStock(getIt<StockRepository>()))
    ..registerLazySingleton(() => GetExpiringBatches(getIt<StockRepository>()))
    ..registerLazySingleton(() => ReceiveBatches(getIt<StockRepository>()))
    ..registerLazySingleton(() => WriteOffBatch(getIt<StockRepository>()))
    ..registerLazySingleton(() => GetStockPeople(getIt<StockRepository>()))
    ..registerFactory(() => StockMovementsCubit(getIt<GetStockMovements>(), getIt<GetWorkspaceAccess>()))
    ..registerFactory(() => StockCubit(getIt<GetCatalog>(), getIt<GetStockMovements>(), getIt<GetExpiringBatches>(),
        getIt<GetStockPeople>(), getIt<GetWorkspaceAccess>()));
}
