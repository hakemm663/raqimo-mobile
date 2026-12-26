import 'package:get_it/get_it.dart';
import '../../core/api/backend_api_client.dart';
import '../../core/cache/snapshot_store.dart';
import '../notifications/domain/usecases/notifications_usecases.dart';
import 'data/datasources/pos_remote_data_source.dart';
import 'data/repositories/pos_repository_impl.dart';
import 'data/held_sales_store_impl.dart';
import 'domain/repositories/held_sales_store.dart';
import 'domain/repositories/pos_repository.dart';
import 'domain/usecases/pos_usecases.dart';
import 'presentation/cubit/cart_cubit.dart';
import 'presentation/cubit/cashier_review_cubit.dart';
import 'presentation/cubit/pos_sale_cubit.dart';
import 'presentation/cubit/returns_cubit.dart';
import 'presentation/cubit/pos_shift_cubit.dart';

void registerPos(GetIt getIt) {
  getIt
    ..registerLazySingleton<PosRemoteDataSource>(
        () => PosRemoteDataSourceImpl(getIt<BackendApiClient>()))
    ..registerLazySingleton<PosRepository>(
        () => PosRepositoryImpl(getIt<PosRemoteDataSource>()))
    ..registerLazySingleton(() => GetCurrentShift(getIt<PosRepository>()))
    ..registerLazySingleton(() => OpenShift(getIt<PosRepository>()))
    ..registerLazySingleton(() => CloseShift(getIt<PosRepository>()))
    ..registerLazySingleton(() => CreatePosOrder(getIt<PosRepository>()))
    ..registerLazySingleton(() => CheckoutPosOrder(getIt<PosRepository>()))
    ..registerLazySingleton(() => LookupReturn(getIt<PosRepository>()))
    ..registerLazySingleton(() => RecordReturn(getIt<PosRepository>()))
    ..registerLazySingleton(() => RecordExchange(getIt<PosRepository>()))
    ..registerLazySingleton(() => GetPosReceipt(getIt<PosRepository>()))
    ..registerFactory(() => PosShiftCubit(
          getIt<GetCurrentShift>(),
          getIt<OpenShift>(),
          getIt<CloseShift>(),
        ))
    ..registerFactory(() => PosSaleCubit(
          getIt<CreatePosOrder>(),
          getIt<CheckoutPosOrder>(),
          getIt<RecordExchange>(),
          getIt<GetPosReceipt>(),
        ))
    ..registerLazySingleton<HeldSalesStore>(() => HeldSalesStoreImpl(getIt<SnapshotStore>()))
    ..registerFactory(() => CartCubit(ReadHeldSales(getIt<HeldSalesStore>()), SaveHeldSales(getIt<HeldSalesStore>())))
    ..registerFactory(() => ReturnsCubit(getIt<LookupReturn>(), getIt<RecordReturn>()))
    ..registerFactory(() => CashierReviewCubit(GetCashierReview(getIt<PosRepository>()), getIt<GetNotifications>()));
}
