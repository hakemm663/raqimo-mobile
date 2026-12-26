import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/product.dart';

abstract interface class ProductRepository {
  /// Paginated product list. Pass [search] to filter by name.
  /// Returns products for the requested page plus [total] (all matching rows
  /// on the server, regardless of pagination). [activeOnly] defaults to true.
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  });

  Future<Either<Failure, Product>> getProduct(String id);

  /// Intelligence dashboard: best sellers, margin leaders, slow movers,
  /// products missing a cost price. All lists are pre-sorted and capped by
  /// the backend.
  Future<Either<Failure, ProductInsights>> getInsights();

  Future<Either<Failure, Product>> createProduct(Product product);

  Future<Either<Failure, Product>> updateProduct(String id, Product product);

  /// Archives (if sold) or deletes (if unused) the product.
  Future<Either<Failure, ({bool deleted, bool archived})>> deleteProduct(
      String id);
}
