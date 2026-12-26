import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/products/presentation/cubit/products_cubit.dart';
import 'package:raqimo/features/products/presentation/cubit/products_state.dart';

class FakeProductRepository implements ProductRepository {
  Either<Failure, ({List<Product> products, int total})>? _listResult;
  Either<Failure, ProductInsights>? _insightsResult;

  void stubList(List<Product> products) =>
      _listResult = right((products: products, total: products.length));
  void stubListFailure(Failure f) => _listResult = left(f);
  void stubInsights(Either<Failure, ProductInsights> r) => _insightsResult = r;

  static ProductInsights emptyInsights() => const ProductInsights(
        totalProducts: 0,
        totalSold: 0,
        totalUnits: 0,
        totalRevenue: 0,
        bestSellers: [],
        marginLeaders: [],
        slowMovers: [],
        missingCost: [],
      );

  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) async =>
      _listResult ?? right((products: const <Product>[], total: 0));

  @override
  Future<Either<Failure, ProductInsights>> getInsights() async =>
      _insightsResult ?? right(emptyInsights());

  @override Future<Either<Failure, Product>> getProduct(String id) => throw UnimplementedError();
  @override Future<Either<Failure, Product>> createProduct(Product p) => throw UnimplementedError();
  @override Future<Either<Failure, Product>> updateProduct(String id, Product p) => throw UnimplementedError();
  @override Future<Either<Failure, ({bool archived, bool deleted})>> deleteProduct(String id) => throw UnimplementedError();
}

Product sampleProduct(String id) => Product(
      id: id,
      name: 'Product $id',
      unitPrice: 100,
      isActive: true,
      timesSold: 0,
      totalQty: 0,
      totalRevenue: 0,
    );

ProductsCubit buildCubit(FakeProductRepository repo) => ProductsCubit(
      getProducts: GetProducts(repo),
      getProductInsights: GetProductInsights(repo),
      createProduct: CreateProduct(repo),
      updateProduct: UpdateProduct(repo),
      deleteProduct: DeleteProduct(repo),
    );

void main() {
  late FakeProductRepository repo;
  late ProductsCubit cubit;

  setUp(() {
    repo = FakeProductRepository();
    cubit = buildCubit(repo);
  });

  tearDown(() => cubit.close());

  test('emits Loaded when products returned', () async {
    repo.stubList(<Product>[sampleProduct('1')]);
    repo.stubInsights(right(FakeProductRepository.emptyInsights()));
    await cubit.load();
    expect(cubit.state, isA<ProductsLoaded>());
  });

  test('totalCount reflects server total, not list length', () async {
    // Stub a page of 3 but server says total is 51.
    repo._listResult = right((
      products: <Product>[
        sampleProduct('1'),
        sampleProduct('2'),
        sampleProduct('3'),
      ],
      total: 51,
    ));
    repo.stubInsights(right(FakeProductRepository.emptyInsights()));
    await cubit.load();
    final s = cubit.state;
    expect(s, isA<ProductsLoaded>());
    expect((s as ProductsLoaded).totalCount, 51);
  });

  test('emits Empty when list is empty', () async {
    repo.stubList(const <Product>[]);
    await cubit.load();
    expect(cubit.state, isA<ProductsEmpty>());
  });

  test('emits Offline on NetworkFailure', () async {
    repo.stubListFailure(const NetworkFailure());
    await cubit.load();
    expect(cubit.state, isA<ProductsOffline>());
  });

  test('emits Error on ServerFailure (not Offline)', () async {
    repo.stubListFailure(const ServerFailure(userMessage: 'Server down'));
    await cubit.load();
    final s = cubit.state;
    expect(s, isA<ProductsError>());
    expect((s as ProductsError).message, 'Server down');
  });
}
