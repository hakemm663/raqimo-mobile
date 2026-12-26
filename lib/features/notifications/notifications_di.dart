import 'package:get_it/get_it.dart';

import 'domain/repositories/notifications_repository.dart';
import 'domain/usecases/notifications_usecases.dart';
import 'presentation/cubit/today_cubit.dart';

/// NEW registrations for the notifications feature that are not yet wired in
/// `core/di/injection.dart`. The lead calls this once after the existing
/// notifications block (NotificationsRepository must already be registered).
void registerNotificationsExtras(GetIt getIt) {
  getIt
    ..registerLazySingleton<GetAttention>(
        () => GetAttention(getIt<NotificationsRepository>()))
    ..registerFactory<TodayCubit>(() => TodayCubit(getIt<GetAttention>()));
}
