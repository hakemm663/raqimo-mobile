import 'package:get_it/get_it.dart';

import '../reports/domain/usecases/get_receivables_aging.dart';
import '../reports/domain/usecases/get_top_debtors.dart';
import 'domain/usecases/get_cached_home_summary.dart';
import 'domain/usecases/get_home_summary.dart';
import 'presentation/cubit/owner_home_cubit.dart';

/// NEW registrations for the rebuilt owner home. The lead calls this once from
/// `core/di/injection.dart` AFTER the reports extras (GetTopDebtors) and the
/// existing home block (GetHomeSummary, GetReceivablesAging) are registered.
///
/// The old HomeCubit + its burn-rate/forecast/smart-tips use cases are no
/// longer used by the home and can be removed from injection.dart.
void registerOwnerHome(GetIt getIt) {
  getIt.registerFactory<OwnerHomeCubit>(() => OwnerHomeCubit(
        getIt<GetHomeSummary>(),
        getIt<GetCachedHomeSummary>(),
        getIt<GetReceivablesAging>(),
        getIt<GetTopDebtors>(),
      ));
}
