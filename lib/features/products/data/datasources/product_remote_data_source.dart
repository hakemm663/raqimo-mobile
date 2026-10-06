import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/product.dart';

abstract interface class ProductRemoteDataSource {
  Future<List<Product>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  });

  Future<Product> getProduct(String id);
  Future<ProductInsights> getInsights();
  Future<Product> createProduct(Product product);
  Future<Product> updateProduct(String id, Product product);
  Future<({bool deleted, bool archived})> deleteProduct(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<Product>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) async {
    final dynamic data = await _client.get('/products', query: <String, String?>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (!activeOnly) 'activeOnly': 'false',
      if (limit != null) 'limit': '$limit',
      if (offset != null) 'offset': '$offset',
    });
    final List<dynamic> rows = data is Map
        ? ((data['data'] as List?) ?? <dynamic>[])
        : (data is List ? data : <dynamic>[]);
    return rows
        .map((e) => Product.fromJson((e as Map).cast<String, dynamic>()))
        .toList(growable: false);
  }

  @override
  Future<Product> getProduct(String id) async {
    final dynamic data = await _client.get('/products/$id');
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return Product.fromJson(json);
  }

  @override
  Future<ProductInsights> getInsights() async {
    final dynamic data = await _client.get('/products/insights');
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return ProductInsights.fromJson(json);
  }

  @override
  Future<Product> createProduct(Product product) async {
    final dynamic data =
        await _client.post('/products', body: product.toCreatePayload());
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return Product.fromJson(json);
  }

  @override
  Future<Product> updateProduct(String id, Product product) async {
    final dynamic data = await _client.patch(
      '/products/$id',
      body: product.toUpdatePayload(),
    );
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return Product.fromJson(json);
  }

  @override
  Future<({bool deleted, bool archived})> deleteProduct(String id) async {
    final dynamic data = await _client.delete('/products/$id');
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return (
      deleted: json['deleted'] as bool? ?? true,
      archived: json['archived'] as bool? ?? false,
    );
  }
}
