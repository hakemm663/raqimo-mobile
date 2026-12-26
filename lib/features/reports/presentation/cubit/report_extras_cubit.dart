import 'package:fpdart/fpdart.dart' show Either, right;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../crm/domain/entities/sales_overview.dart';
import '../../../crm/domain/usecases/crm_usecases.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import 'reports_state.dart' show CardData, CardErr, CardOk;

/// What does not follow the period. [sales] is null for a business without
/// deals; when only that part fails, the rest still shows.
typedef ReportExtras = ({WorkspaceAccess? access, CardData<SalesOverview>? sales});

class ReportExtrasCubit extends LoadCubit<ReportExtras> {
  ReportExtrasCubit(this._overview, super._access);
  final GetSalesOverview _overview;

  @override
  Future<Either<Failure, ReportExtras>> fetch(WorkspaceAccess? access) async => right((
        access: access,
        sales: access == null || !access.can('crm')
            ? null
            : (await _overview()).fold((_) => const CardErr<SalesOverview>(), CardOk<SalesOverview>.new),
      ));
}
