import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remote);
  final ProductRemoteDataSource _remote;

  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) =>
      _guard(() => _remote.getProducts(
            search: search,
            activeOnly: activeOnly,
            limit: limit,
            offset: offset,
          ));

  @override
  Future<Either<Failure, Product>> getProduct(String id) =>
      _guard(() => _remote.getProduct(id));

  @override
  Future<Either<Failure, ProductInsights>> getInsights() =>
      _guard(() => _remote.getInsights());

  @override
  Future<Either<Failure, Product>> createProduct(Product product) =>
      _guard(() => _remote.createProduct(product));

  @override
  Future<Either<Failure, Product>> updateProduct(String id, Product product) =>
      _guard(() => _remote.updateProduct(id, product));

  @override
  Future<Either<Failure, ({bool deleted, bool archived})>> deleteProduct(
      String id) =>
      _guard(() => _remote.deleteProduct(id));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
