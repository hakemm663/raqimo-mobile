import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../catalog.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductsParams {
  const GetProductsParams({
    this.search,
    this.activeOnly = true,
    this.limit,
    this.offset,
  });

  final String? search;
  final bool activeOnly;
  final int? limit;
  final int? offset;
}

class GetProducts
    implements
        UseCase<({List<Product> products, int total}), GetProductsParams> {
  const GetProducts(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, ({List<Product> products, int total})>> call(
          GetProductsParams p) =>
      _repository.getProducts(
        search: p.search,
        activeOnly: p.activeOnly,
        limit: p.limit,
        offset: p.offset,
      );
}

class GetProduct implements UseCase<Product, String> {
  const GetProduct(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(String id) =>
      _repository.getProduct(id);
}

class GetProductInsights implements UseCase<ProductInsights, NoParams> {
  const GetProductInsights(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, ProductInsights>> call(NoParams _) =>
      _repository.getInsights();
}

class CreateProduct implements UseCase<Product, Product> {
  const CreateProduct(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(Product product) =>
      _repository.createProduct(product);
}

class UpdateProductParams {
  const UpdateProductParams({required this.id, required this.product});
  final String id;
  final Product product;
}

class UpdateProduct
    implements UseCase<Product, UpdateProductParams> {
  const UpdateProduct(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(UpdateProductParams p) =>
      _repository.updateProduct(p.id, p.product);
}

class DeleteProduct
    implements UseCase<({bool deleted, bool archived}), String> {
  const DeleteProduct(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, ({bool deleted, bool archived})>> call(String id) =>
      _repository.deleteProduct(id);
}

/// Everything on sale, page after page, so a scan or a search misses nothing.
class GetCatalog {
  const GetCatalog(this._repository);
  final ProductRepository _repository;
  static const int _page = 100;

  Future<Either<Failure, Catalog>> call() async {
    final List<Product> all = <Product>[];
    while (true) {
      final Either<Failure, ({List<Product> products, int total})> r =
          await _repository.getProducts(activeOnly: true, limit: _page, offset: all.length);
      final ({List<Product> products, int total})? page = r.toNullable();
      if (page == null) return left(r.getLeft().toNullable()!);
      all.addAll(page.products);
      if (page.products.isEmpty || all.length >= page.total) return right(Catalog(all));
    }
  }
}
