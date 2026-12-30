import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../products/domain/catalog.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/purchasing.dart';
import '../../domain/purchasing_usecases.dart';

typedef PurchasingData = ({
  List<BuySuggestion> suggestions,
  List<PurchaseOrder> orders,
  List<Supplier> suppliers,
  bool canWrite,
});

class PurchasingCubit extends LoadCubit<PurchasingData> {
  PurchasingCubit(super.access, this._get);
  final GetPurchasing _get;

  @override
  Future<Either<Failure, PurchasingData>> fetch(WorkspaceAccess? access) async => (await _get()).map((r) => (
        suggestions: r.$1,
        orders: r.$2,
        suppliers: r.$3,
        canWrite: access?.canWrite('purchasing') ?? false,
      ));
}

/// [canApprove]: owner or admin; they also cancel.
typedef PurchaseView = ({PurchaseOrder order, bool canWrite, bool canApprove});

class PurchaseOrderCubit extends LoadCubit<PurchaseView> {
  PurchaseOrderCubit(super.access, this._get, this._setStatus, this.id);
  final GetPurchaseOrder _get;
  final SetPurchaseStatus _setStatus;
  final String id;

  @override
  Future<Either<Failure, PurchaseView>> fetch(WorkspaceAccess? access) async =>
      (await _get(id)).map((PurchaseOrder o) =>
          (order: o, canWrite: access?.canWrite('purchasing') ?? false, canApprove: access?.isManager ?? false));

  /// Null when it worked.
  Future<Failure?> setStatus(PurchaseStatus status) async =>
      (await _setStatus(id, status)).fold((Failure f) => f, (PurchaseOrder o) {
        show(o);
        return null;
      });

  void show(PurchaseOrder o) {
    if (isClosed) return;
    if (state case LoadDone<PurchaseView>(:final PurchaseView data)) {
      emit(LoadDone<PurchaseView>((order: o, canWrite: data.canWrite, canApprove: data.canApprove)));
    }
  }
}

/// [needExpiry]: products whose batches are watched; the server wants a date.
typedef ReceiveView = ({PurchaseOrder order, Set<String> needExpiry});

class ReceiveCubit extends LoadCubit<ReceiveView> {
  ReceiveCubit(super.access, this._get, this._catalog, this._receive, this.id);
  final GetPurchaseOrder _get;
  final GetCatalog _catalog;
  final ReceivePurchase _receive;
  final String id;

  @override
  Future<Either<Failure, ReceiveView>> fetch(WorkspaceAccess? access) async {
    final Future<Either<Failure, Catalog>> catalog = _catalog();
    final Either<Failure, PurchaseOrder> order = await _get(id);
    // Without the products it still works: the server says when a date is missing.
    final List<Product> products = (await catalog).toNullable()?.products ?? const <Product>[];
    return order.map((PurchaseOrder o) => (
          order: o,
          needExpiry: <String>{
            for (final Product p in products)
              if (p.trackBatches) p.id,
          },
        ));
  }

  Future<Either<Failure, Received>> save(List<ReceiveLine> lines) => _receive(id, lines);
}

typedef SupplierView = ({Supplier supplier, bool canWrite});

class SupplierCubit extends LoadCubit<SupplierView> {
  SupplierCubit(super.access, this._get, this.id);
  final GetSupplier _get;
  final String id;

  @override
  Future<Either<Failure, SupplierView>> fetch(WorkspaceAccess? access) async =>
      (await _get(id)).map((Supplier s) => (supplier: s, canWrite: access?.canWrite('purchasing') ?? false));
}
