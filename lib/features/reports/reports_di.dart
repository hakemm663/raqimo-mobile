import 'package:get_it/get_it.dart';

import 'domain/repositories/reports_repository.dart';
import 'domain/usecases/get_cash_flow.dart';
import 'domain/usecases/get_decisions.dart';
import 'presentation/cubit/cash_flow_cubit.dart';
import 'presentation/cubit/decisions_cubit.dart';

/// Extra registrations for the reports feature that are not in
/// `core/di/injection.dart`. GetDecisions and GetTopDebtors are registered
/// in injection.dart (reports block) and must NOT be duplicated here.
void registerReportsExtras(GetIt getIt) {
  getIt
    ..registerLazySingleton<GetCashFlow>(
        () => GetCashFlow(getIt<ReportsRepository>()))
    ..registerFactory<DecisionsCubit>(() => DecisionsCubit(getIt<GetDecisions>()))
    ..registerFactory<CashFlowCubit>(() => CashFlowCubit(getIt<GetCashFlow>()));
}
