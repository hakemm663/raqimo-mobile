import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({
    required GetProducts getProducts,
    required GetProductInsights getProductInsights,
    required CreateProduct createProduct,
    required UpdateProduct updateProduct,
    required DeleteProduct deleteProduct,
  })  : _getProducts = getProducts,
        _getProductInsights = getProductInsights,
        _createProduct = createProduct,
        _updateProduct = updateProduct,
        _deleteProduct = deleteProduct,
        super(const ProductsInitial());

  final GetProducts _getProducts;
  final GetProductInsights _getProductInsights;
  final CreateProduct _createProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;

  /// Load page 1 of products (up to 50), then page through any remaining rows
  /// so the full catalogue is in memory. The server total (from the pagination
  /// envelope) is stored in [ProductsLoaded.totalCount] so the "All (N)" chip
  /// always shows the real number, even before the later pages arrive.
  Future<void> load() async {
    emit(const ProductsLoading());

    const int _pageSize = 50;

    // Load first page and insights in parallel.
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _getProducts(const GetProductsParams(limit: _pageSize, offset: 0)),
      _getProductInsights(const NoParams()),
    ]);

    final page1Result =
        results[0] as Either<Failure, ({List<Product> products, int total})>;
    final insightsResult = results[1] as Either<Failure, ProductInsights>;

    // If the first page failed, surface the error immediately.
    if (page1Result.isLeft()) {
      final failure = page1Result.fold((f) => f, (_) => throw StateError(''));
      if (failure is NetworkFailure) {
        emit(const ProductsOffline());
      } else {
        emit(ProductsError(_mapFailureToMessage(failure)));
      }
      return;
    }

    final ({List<Product> products, int total}) page1 =
        page1Result.getOrElse((_) => (products: <Product>[], total: 0));

    if (page1.products.isEmpty && page1.total == 0) {
      emit(const ProductsEmpty());
      return;
    }

    // Eagerly fetch remaining pages so the full list is loaded up-front.
    List<Product> all = List<Product>.of(page1.products);
    if (page1.total > page1.products.length) {
      int offset = page1.products.length;
      while (offset < page1.total) {
        final result = await _getProducts(
            GetProductsParams(limit: _pageSize, offset: offset));
        final extra = result.fold((_) => <Product>[], (v) => v.products);
        if (extra.isEmpty) break;
        all = <Product>[...all, ...extra];
        offset += extra.length;
      }
    }

    final insights = insightsResult.fold(
      (_) => ProductInsights(
        totalProducts: page1.total,
        totalSold: all.where((Product p) => p.timesSold > 0).length,
        totalUnits:
            all.fold<double>(0, (double s, Product p) => s + p.totalQty),
        totalRevenue:
            all.fold<double>(0, (double s, Product p) => s + p.totalRevenue),
        bestSellers: const <ProductInsightItem>[],
        marginLeaders: const <ProductInsightItem>[],
        slowMovers: const <ProductInsightItem>[],
        missingCost: const <ProductInsightItem>[],
      ),
      (ProductInsights i) => i,
    );
    emit(ProductsLoaded(
      products: all,
      insights: insights,
      totalCount: page1.total,
    ));
  }

  Future<void> createProduct(Product product) async {
    final loaded = state;
    if (loaded is! ProductsLoaded) return;
    emit(loaded.copyWith(submission: const FormSubmitting()));

    final result = await _createProduct(product);
    result.fold(
      (failure) => emit(
        loaded.copyWith(
          submission: FormFailure(_mapFailureToMessage(failure)),
        ),
      ),
      (_) async {
        emit(loaded.copyWith(submission: const FormSuccess()));
        await load();
      },
    );
  }

  Future<void> updateProduct(String id, Product product) async {
    final loaded = state;
    if (loaded is! ProductsLoaded) return;
    emit(loaded.copyWith(submission: const FormSubmitting()));

    final result = await _updateProduct(
      UpdateProductParams(id: id, product: product),
    );
    result.fold(
      (failure) => emit(
        loaded.copyWith(
          submission: FormFailure(_mapFailureToMessage(failure)),
        ),
      ),
      (_) async {
        emit(loaded.copyWith(submission: const FormSuccess()));
        await load();
      },
    );
  }

  Future<void> deleteProduct(String id) async {
    final loaded = state;
    if (loaded is! ProductsLoaded) return;
    emit(loaded.copyWith(submission: const FormSubmitting()));

    final result = await _deleteProduct(id);
    result.fold(
      (failure) => emit(
        loaded.copyWith(
          submission: FormFailure(_mapFailureToMessage(failure)),
        ),
      ),
      (_) async {
        emit(loaded.copyWith(submission: const FormSuccess()));
        await load();
      },
    );
  }

  String _mapFailureToMessage(Failure failure) => switch (failure) {
        ServerFailure(:final String? userMessage) => userMessage ?? 'Server error. Please try again later.',
        NetworkFailure() => 'No internet connection.',
        _ => 'Something went wrong.',
      };
}
