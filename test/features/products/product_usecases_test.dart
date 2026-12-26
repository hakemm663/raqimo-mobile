import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';

final _stub = Product.fromJson(<String, dynamic>{
  'id': 'p-1',
  'name': 'Widget',
  'unit_price': 25.0,
  'is_active': true,
  'times_sold': 0,
  'total_qty': 0,
  'total_revenue': 0,
});

final _stubInsights = ProductInsights.fromJson(<String, dynamic>{
  'totals': {'products': 1, 'sold': 0, 'revenue': 0},
  'bestSellers': <dynamic>[],
  'marginLeaders': <dynamic>[],
  'slowMovers': <dynamic>[],
  'missingCost': <dynamic>[],
});

class _OkRepo implements ProductRepository {
  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) async =>
      right((products: <Product>[_stub], total: 1));

  @override
  Future<Either<Failure, Product>> getProduct(String id) async => right(_stub);

  @override
  Future<Either<Failure, ProductInsights>> getInsights() async =>
      right(_stubInsights);

  @override
  Future<Either<Failure, Product>> createProduct(Product p) async => right(p);

  @override
  Future<Either<Failure, Product>> updateProduct(String id, Product p) async =>
      right(p);

  @override
  Future<Either<Failure, ({bool archived, bool deleted})>> deleteProduct(
      String id) async =>
      right((deleted: true, archived: false));
}

class _ErrRepo implements ProductRepository {
  final Failure fail = const ServerFailure(userMessage: 'Not allowed.');

  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) async =>
      left(fail);

  @override
  Future<Either<Failure, Product>> getProduct(String id) async => left(fail);

  @override
  Future<Either<Failure, ProductInsights>> getInsights() async => left(fail);

  @override
  Future<Either<Failure, Product>> createProduct(Product p) async => left(fail);

  @override
  Future<Either<Failure, Product>> updateProduct(String id, Product p) async =>
      left(fail);

  @override
  Future<Either<Failure, ({bool archived, bool deleted})>> deleteProduct(
      String id) async =>
      left(fail);
}

void main() {
  group('GetProducts', () {
    test('right path returns list', () async {
      final uc = GetProducts(_OkRepo());
      final result = await uc(const GetProductsParams());
      expect(result.isRight(), true);
      expect(result.getOrElse((_) => (products: <Product>[], total: 0)).products, hasLength(1));
    });

    test('left path surfaces failure', () async {
      final uc = GetProducts(_ErrRepo());
      final result = await uc(const GetProductsParams());
      expect(result.isLeft(), true);
    });
  });

  group('GetProductInsights', () {
    test('right path returns insights', () async {
      final uc = GetProductInsights(_OkRepo());
      final result = await uc(const NoParams());
      expect(result.isRight(), true);
    });

    test('left path surfaces failure', () async {
      final uc = GetProductInsights(_ErrRepo());
      final result = await uc(const NoParams());
      expect(result.isLeft(), true);
    });
  });

  group('CreateProduct', () {
    test('right path returns created product', () async {
      final uc = CreateProduct(_OkRepo());
      final result = await uc(_stub);
      expect(result.isRight(), true);
    });

    test('left path surfaces failure', () async {
      final uc = CreateProduct(_ErrRepo());
      final result = await uc(_stub);
      expect(result.isLeft(), true);
    });
  });

  group('DeleteProduct', () {
    test('right path returns deleted:true', () async {
      final uc = DeleteProduct(_OkRepo());
      final result = await uc('p-1');
      result.fold((_) => fail('expected right'), (r) => expect(r.deleted, true));
    });

    test('left path surfaces failure', () async {
      final uc = DeleteProduct(_ErrRepo());
      final result = await uc('p-1');
      expect(result.isLeft(), true);
    });
  });
}
