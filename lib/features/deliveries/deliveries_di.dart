import 'package:get_it/get_it.dart';
import 'data/delivery_detail_remote_data_source.dart';
import 'data/delivery_detail_repository_impl.dart';
import 'domain/repositories/delivery_detail_repository.dart';
import 'domain/usecases/delivery_detail_usecases.dart';
import 'presentation/cubit/delivery_detail_cubit.dart';
import 'presentation/cubit/new_delivery_cubit.dart';

/// Registers delivery-detail dependencies (GET /{id}, assign, full progress).
/// Core deliveries list (DeliveriesCubit) remains in injection.dart.
/// Call this once from your DI setup.
void registerDeliveries(GetIt getIt) {
  getIt
    ..registerLazySingleton<DeliveryDetailRemoteDataSource>(
        () => DeliveryDetailRemoteDataSource(getIt()))
    ..registerLazySingleton<DeliveryDetailRepository>(
        () => DeliveryDetailRepositoryImpl(getIt()))
    ..registerLazySingleton<GetDeliveryDetail>(() => GetDeliveryDetail(getIt()))
    ..registerLazySingleton<AssignDelivery>(() => AssignDelivery(getIt()))
    ..registerLazySingleton<ProgressDelivery>(() => ProgressDelivery(getIt()))
    ..registerLazySingleton<CreateDelivery>(() => CreateDelivery(getIt()))
    ..registerFactory<NewDeliveryCubit>(
        () => NewDeliveryCubit(getIt(), getIt(), getIt(), getIt()))
    ..registerFactory<DeliveryDetailCubit>(
        () => DeliveryDetailCubit(getIt(), getIt(), getIt()));
}
