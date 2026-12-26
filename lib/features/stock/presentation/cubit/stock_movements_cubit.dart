import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/stock.dart';
import '../../domain/usecases/stock_usecases.dart';

/// One product's history. [movements] is null while it loads.
typedef StockMovementsState = ({Either<Failure, List<StockMovement>>? movements, bool canWrite});

class StockMovementsCubit extends Cubit<StockMovementsState> {
  StockMovementsCubit(this._get, this._access) : super((movements: null, canWrite: false));
  final GetStockMovements _get;
  final GetWorkspaceAccess _access;

  Future<void> load(String productId) async {
    final Future<Either<Failure, WorkspaceAccess>> access = _access(const NoParams());
    final Either<Failure, List<StockMovement>> r = await _get(productId: productId);
    final bool canWrite = (await access).toNullable()?.canWrite('inventory') ?? false;
    if (!isClosed) emit((movements: r, canWrite: canWrite));
  }
}
