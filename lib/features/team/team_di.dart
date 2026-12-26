import 'package:get_it/get_it.dart';
import 'data/address_repository_impl.dart';
import 'data/address_search_data_source.dart';
import 'data/team_location_remote_data_source.dart';
import 'data/team_location_repository_impl.dart';
import 'domain/repositories/address_repository.dart';
import 'domain/repositories/team_location_repository.dart';
import 'domain/usecases/address_usecases.dart';
import 'domain/usecases/team_location_usecases.dart';
import 'presentation/cubit/team_board_cubit.dart';
import 'presentation/cubit/team_location_cubit.dart';
import 'presentation/cubit/workplace_cubit.dart';

/// Registers the Team page dependencies.
/// GetLeave, DecideLeave, CreateEmployee and GetCurrentPosition stay in
/// injection.dart (workspace) and are resolved here by type.
/// Call this once from your DI setup.
void registerTeam(GetIt getIt) {
  getIt
    ..registerLazySingleton<TeamLocationRemoteDataSource>(() => TeamLocationRemoteDataSource(getIt()))
    ..registerLazySingleton<TeamLocationRepository>(() => TeamLocationRepositoryImpl(getIt()))
    ..registerLazySingleton<GetTeamOverview>(() => GetTeamOverview(getIt()))
    ..registerLazySingleton<GetTeamLocations>(() => GetTeamLocations(getIt()))
    ..registerLazySingleton<GetCompanyGeofence>(() => GetCompanyGeofence(getIt()))
    ..registerLazySingleton<SetCompanyGeofence>(() => SetCompanyGeofence(getIt()))
    ..registerLazySingleton<InviteEmployee>(() => InviteEmployee(getIt()))
    ..registerLazySingleton<AddressSearchDataSource>(() => AddressSearchDataSource())
    ..registerLazySingleton<AddressRepository>(() => AddressRepositoryImpl(getIt()))
    ..registerLazySingleton<SearchAddress>(() => SearchAddress(getIt()))
    ..registerFactory<TeamLocationCubit>(() => TeamLocationCubit(getIt()))
    ..registerFactory<InviteCubit>(() => InviteCubit(getIt()))
    ..registerFactory<TeamBoardCubit>(() => TeamBoardCubit(
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
        ))
    ..registerFactory<WorkplaceCubit>(() => WorkplaceCubit(
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
        ));
}
