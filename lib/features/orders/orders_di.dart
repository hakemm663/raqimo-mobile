import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../../core/api/saved_copy_client.dart';
import 'data/datasources/orders_remote_data_source.dart';
import 'data/repositories/orders_repository_impl.dart';
import 'domain/repositories/orders_repository.dart';
import 'domain/usecases/order_usecases.dart';
import 'presentation/cubit/kitchen_cubit.dart';
import 'presentation/cubit/new_order_cubit.dart';
import 'presentation/cubit/order_detail_cubit.dart';
import 'presentation/cubit/orders_cubit.dart';

void registerOrders(GetIt getIt) {
  getIt
    ..registerLazySingleton<OrdersRepository>(
        () => OrdersRepositoryImpl(OrdersRemoteDataSource(getIt<BackendApiClient>())))
    ..registerLazySingleton(() => GetOrders(getIt()))
    ..registerLazySingleton(() => SearchOrders(getIt()))
    ..registerLazySingleton(() => GetOrder(getIt()))
    ..registerLazySingleton(() => CreateOrder(getIt()))
    ..registerLazySingleton(() => ChangeOrderStatus(getIt()))
    ..registerLazySingleton(() => CheckoutOrder(getIt()))
    ..registerFactory(() => OrdersCubit(getIt(), getIt(), getIt(), getIt(),
        saved: GetOrders(OrdersRepositoryImpl(OrdersRemoteDataSource(getIt<SavedCopyClient>())))))
    ..registerFactory(() => OrderDetailCubit(getIt(), getIt(), getIt(), getIt()))
    ..registerFactory(() => KitchenCubit(getIt(), getIt(), getIt()))
    ..registerFactory(() => NewOrderCubit(getIt(), getIt()));
}
