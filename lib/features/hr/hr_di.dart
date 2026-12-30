import 'package:get_it/get_it.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/employee_remote_data_source.dart';
import 'data/employee_repository_impl.dart';
import 'data/payslip_remote_data_source.dart';
import 'data/payslip_repository_impl.dart';
import 'data/shift_remote_data_source.dart';
import 'data/shift_repository_impl.dart';
import 'domain/repositories/employee_repository.dart';
import 'domain/repositories/payslip_repository.dart';
import 'domain/repositories/shift_repository.dart';
import 'domain/usecases/employee_usecases.dart';
import 'domain/usecases/payslip_usecases.dart';
import 'domain/usecases/shift_usecases.dart';
import 'presentation/cubit/employee_cubit.dart';
import 'presentation/cubit/payslip_cubit.dart';
import 'presentation/cubit/shifts_cubit.dart';

/// Registers HR payslip and employee dependencies.
/// Core HR (MyHrCubit, GetMyHr, GetLeave, DecideLeave, GetHrDocumentUrl) stay in
/// injection.dart; this reuses them for the manager's employee page.
/// Call this once from your DI setup.
void registerHr(GetIt getIt) {
  getIt
    // Payslips
    ..registerLazySingleton<PayslipRemoteDataSource>(() => PayslipRemoteDataSource(getIt()))
    ..registerLazySingleton<PayslipRepository>(() => PayslipRepositoryImpl(getIt()))
    ..registerLazySingleton<GetMyPayslips>(() => GetMyPayslips(getIt()))
    ..registerFactory<PayslipCubit>(() => PayslipCubit(getIt()))
    // Employee detail (manager)
    ..registerLazySingleton<EmployeeRemoteDataSource>(() => EmployeeRemoteDataSource(getIt()))
    ..registerLazySingleton<EmployeeRepository>(() => EmployeeRepositoryImpl(getIt()))
    ..registerLazySingleton<GetEmployee>(() => GetEmployee(getIt()))
    ..registerLazySingleton<GetEmployeeAttendance>(() => GetEmployeeAttendance(getIt()))
    ..registerLazySingleton<GetEmployeeDocuments>(() => GetEmployeeDocuments(getIt()))
    ..registerLazySingleton<GetEmployeeGoals>(() => GetEmployeeGoals(getIt()))
    ..registerLazySingleton<GetEmployeeTasks>(() => GetEmployeeTasks(getIt()))
    ..registerLazySingleton<UpdateEmployee>(() => UpdateEmployee(getIt()))
    ..registerLazySingleton<ArchiveEmployee>(() => ArchiveEmployee(getIt()))
    ..registerLazySingleton<RestoreEmployee>(() => RestoreEmployee(getIt()))
    ..registerLazySingleton<AddEmployeeDocument>(() => AddEmployeeDocument(getIt()))
    ..registerLazySingleton<GetEmployeeReviews>(() => GetEmployeeReviews(getIt()))
    ..registerLazySingleton<AddEmployeeReview>(() => AddEmployeeReview(getIt()))
    ..registerFactoryParam<EmployeeCubit, String, void>((String id, _) => EmployeeCubit(
          id,
          getEmployee: getIt<GetEmployee>(),
          getAttendance: getIt<GetEmployeeAttendance>(),
          getDocuments: getIt<GetEmployeeDocuments>(),
          getGoals: getIt<GetEmployeeGoals>(),
          getTasks: getIt<GetEmployeeTasks>(),
          getPayslips: getIt<GetMyPayslips>(),
          getLeave: getIt<GetLeave>(),
          updateEmployee: getIt<UpdateEmployee>(),
          archiveEmployee: getIt<ArchiveEmployee>(),
          restoreEmployee: getIt<RestoreEmployee>(),
          decideLeave: getIt<DecideLeave>(),
          documentUrl: getIt<GetHrDocumentUrl>(),
          addDocument: getIt<AddEmployeeDocument>(),
          getReviews: getIt<GetEmployeeReviews>(),
          addReview: getIt<AddEmployeeReview>(),
          getShifts: getIt<GetShifts>(),
        ))
    // Shifts
    ..registerLazySingleton<ShiftRemoteDataSource>(() => ShiftRemoteDataSource(getIt()))
    ..registerLazySingleton<ShiftRepository>(() => ShiftRepositoryImpl(getIt()))
    ..registerLazySingleton<GetShifts>(() => GetShifts(getIt()))
    ..registerLazySingleton<SaveShift>(() => SaveShift(getIt()))
    ..registerLazySingleton<RemoveShift>(() => RemoveShift(getIt()))
    ..registerFactory<ShiftsCubit>(() => ShiftsCubit(getIt(), getIt(), getIt(), getIt()));
}
