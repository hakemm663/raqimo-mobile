import 'package:flutter_bloc/flutter_bloc.dart';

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

  Future<void> load() async {
    emit(const ProductsLoading());

    final productsResult = await _getProducts(
      // Match the web request (plain /products): the mobile's activeOnly=false
      // query uniquely triggered the production 500. Active products only.
      const GetProductsParams(),
    );
    final insightsResult = await _getProductInsights(const NoParams());

    productsResult.fold(
      (failure) => emit(ProductsError(_mapFailureToMessage(failure))),
      (products) {
        // Resilient: if the insights endpoint is down, still show the product
        // list with basic totals computed on-device, rather than failing the
        // whole page. (The backend /products/insights can 500 independently.)
        final insights = insightsResult.fold(
          (_) => ProductInsights(
            totalProducts: products.length,
            totalSold: products.where((Product p) => p.timesSold > 0).length,
            totalRevenue:
                products.fold<double>(0, (double s, Product p) => s + p.totalRevenue),
            bestSellers: const <ProductInsightItem>[],
            marginLeaders: const <ProductInsightItem>[],
            slowMovers: const <ProductInsightItem>[],
            missingCost: const <ProductInsightItem>[],
          ),
          (ProductInsights i) => i,
        );
        emit(ProductsLoaded(products: products, insights: insights));
      },
    );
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
        ServerFailure() => 'Server error. Please try again later.',
        NetworkFailure() => 'No internet connection.',
        _ => 'Something went wrong.',
      };
}
