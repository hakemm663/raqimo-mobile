import 'package:get_it/get_it.dart';

import 'data/datasources/onboarding_remote_data_source.dart';
import 'data/repositories/onboarding_repository_impl.dart';
import 'domain/repositories/onboarding_repository.dart';
import 'domain/usecases/onboarding_usecases.dart';
import 'presentation/cubit/onboarding_cubit.dart';

/// Registrations for the onboarding (guided first-steps) feature. The lead
/// calls this once from `core/di/injection.dart`. Depends only on the shared
/// BackendApiClient already registered there.
void registerOnboarding(GetIt getIt) {
  getIt
    ..registerLazySingleton<OnboardingRemoteDataSource>(
        () => OnboardingRemoteDataSourceImpl(getIt()))
    ..registerLazySingleton<OnboardingRepository>(
        () => OnboardingRepositoryImpl(getIt<OnboardingRemoteDataSource>()))
    ..registerLazySingleton<GetOnboardingSteps>(
        () => GetOnboardingSteps(getIt<OnboardingRepository>()))
    ..registerLazySingleton<SkipOnboardingStep>(
        () => SkipOnboardingStep(getIt<OnboardingRepository>()))
    ..registerFactory<OnboardingCubit>(
        () => OnboardingCubit(getIt<GetOnboardingSteps>(), getIt<SkipOnboardingStep>()));
}
