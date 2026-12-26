import 'package:get_it/get_it.dart';
import 'data/attendance_action_remote_data_source.dart';
import 'data/attendance_action_repository_impl.dart';
import 'domain/repositories/attendance_action_repository.dart';
import 'domain/usecases/attendance_action_usecases.dart';

/// Registers attendance action dependencies (break, ping, away).
/// Core attendance (AttendanceCubit, ClockIn, ClockOut) remain in injection.dart.
/// Call this once from your DI setup.
void registerAttendance(GetIt getIt) {
  getIt
    ..registerLazySingleton<AttendanceActionRemoteDataSource>(
        () => AttendanceActionRemoteDataSource(getIt()))
    ..registerLazySingleton<AttendanceActionRepository>(
        () => AttendanceActionRepositoryImpl(getIt()))
    ..registerLazySingleton<StartBreak>(() => StartBreak(getIt()))
    ..registerLazySingleton<EndBreak>(() => EndBreak(getIt()))
    ..registerLazySingleton<PingAttendance>(() => PingAttendance(getIt()))
    ..registerLazySingleton<LogAway>(() => LogAway(getIt()));
}
