import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import 'data/purchasing_repository_impl.dart';
import 'domain/purchasing_repository.dart';
import 'domain/purchasing_usecases.dart';
import 'presentation/cubit/purchasing_cubits.dart';

void registerPurchasing(GetIt getIt) {
  getIt.registerLazySingleton<PurchasingRepository>(() => PurchasingRepositoryImpl(getIt<BackendApiClient>()));
  registerPurchasingUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerPurchasingUseCases(GetIt getIt) => getIt
  ..registerLazySingleton(() => GetPurchasing(getIt()))
  ..registerLazySingleton(() => GetPurchaseOrder(getIt()))
  ..registerLazySingleton(() => SavePurchaseOrder(getIt()))
  ..registerLazySingleton(() => SetPurchaseStatus(getIt()))
  ..registerLazySingleton(() => ReceivePurchase(getIt()))
  ..registerLazySingleton(() => GetSupplier(getIt()))
  ..registerLazySingleton(() => SaveSupplier(getIt()))
  ..registerLazySingleton(() => SetSupplierProduct(getIt()))
  ..registerFactory(() => PurchasingCubit(getIt(), getIt()))
  ..registerFactoryParam<PurchaseOrderCubit, String, void>(
      (String id, _) => PurchaseOrderCubit(getIt(), getIt(), getIt(), id))
  ..registerFactoryParam<ReceiveCubit, String, void>(
      (String id, _) => ReceiveCubit(getIt(), getIt(), getIt(), getIt(), id))
  ..registerFactoryParam<SupplierCubit, String, void>((String id, _) => SupplierCubit(getIt(), getIt(), id));
