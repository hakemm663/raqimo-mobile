import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../products/domain/catalog.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/stock.dart';
import '../../domain/usecases/stock_usecases.dart';

sealed class StockState {
  const StockState();
}

class StockLoading extends StockState {
  const StockLoading();
}

class StockFailed extends StockState {
  const StockFailed(this.failure);
  final Failure failure;
}

class StockLoaded extends StockState {
  StockLoaded({
    required Catalog catalog,
    required this.movements,
    required this.hasMore,
    required this.canWrite,
    this.batches = const <StockBatch>[],
    this.people = const <String, String>{},
  }) : counted = <Product>[
          // A style with sizes holds no stock itself.
          for (final Product p in catalog.products)
            if (p.trackStock == true && catalog.variantsOf(p).isEmpty) p,
        ];

  StockLoaded._(this.counted, this.movements, this.hasMore, this.canWrite, this.batches, this.people);

  final List<Product> counted;
  final List<StockMovement> movements;
  final bool hasMore;
  final bool canWrite;

  /// Expired, or expiring within 90 days.
  final List<StockBatch> batches;

  /// Names by user id; empty for people who may not read the team.
  final Map<String, String> people;

  /// At or below the reorder point (5 when none is set), as the server counts it.
  late final List<Product> low = <Product>[
    for (final Product p in counted)
      if ((p.stockQty ?? 0) <= (p.lowStockThreshold ?? 5)) p,
  ]..sort((Product a, Product b) => (a.stockQty ?? 0).compareTo(b.stockQty ?? 0));

  int get out => counted.where((Product p) => (p.stockQty ?? 0) <= 0).length;

  StockLoaded withMore(List<StockMovement> next, {required bool hasMore}) =>
      StockLoaded._(counted, <StockMovement>[...movements, ...next], hasMore, canWrite, batches, people);
}

class StockCubit extends Cubit<StockState> {
  StockCubit(this._catalog, this._movements, this._batches, this._people, this._access) : super(const StockLoading());
  final GetCatalog _catalog;
  final GetStockMovements _movements;
  final GetExpiringBatches _batches;
  final GetStockPeople _people;
  final GetWorkspaceAccess _access;

  static const int _page = 50;
  bool _loadingMore = false;

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const StockLoading());
    final WorkspaceAccess? access = (await _access(const NoParams())).toNullable();
    final Future<Either<Failure, List<StockMovement>>> moves = _movements();
    // Extras: the page is still useful when one of them is refused.
    final Future<Either<Failure, Map<String, String>>>? people = access?.isManager ?? false ? _people() : null;
    final Either<Failure, Catalog> catalog = await _catalog();
    final Either<Failure, List<StockMovement>> m = await moves;
    final Catalog? c = catalog.toNullable();
    final List<StockBatch> batches = c != null && c.products.any((Product p) => p.trackBatches)
        ? (await _batches()).toNullable() ?? const <StockBatch>[]
        : const <StockBatch>[];
    final Map<String, String> names = (await people)?.toNullable() ?? const <String, String>{};
    if (isClosed) return;
    final Failure? failure = catalog.getLeft().toNullable() ?? m.getLeft().toNullable();
    if (failure != null) {
      if (!quiet || state is! StockLoaded) emit(StockFailed(failure));
      return;
    }
    final List<StockMovement> rows = m.toNullable()!;
    emit(StockLoaded(
      catalog: c!,
      movements: rows,
      hasMore: rows.length == _page,
      canWrite: access?.canWrite('inventory') ?? false,
      batches: batches,
      people: names,
    ));
  }

  Future<void> loadOlder() async {
    final StockState s = state;
    if (s is! StockLoaded || !s.hasMore || _loadingMore) return;
    _loadingMore = true;
    final Either<Failure, List<StockMovement>> r = await _movements(offset: s.movements.length);
    _loadingMore = false;
    if (isClosed || !identical(state, s)) return;
    if (r.toNullable() case final List<StockMovement> next) emit(s.withMore(next, hasMore: next.length == _page));
  }
}
