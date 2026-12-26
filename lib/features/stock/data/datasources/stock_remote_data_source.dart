import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/stock.dart';
import '../models/stock_models.dart';

class StockRemoteDataSource {
  const StockRemoteDataSource(this._client);
  final BackendApiClient _client;

  static List<Map<String, dynamic>> _rows(dynamic data) => <Map<String, dynamic>>[
        for (final dynamic r in unwrapList(data)) (r as Map<dynamic, dynamic>).cast<String, dynamic>()
      ];

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<List<StockMovement>> getMovements({String? productId, int offset = 0, int limit = 50}) async =>
      <StockMovement>[
        for (final Map<String, dynamic> r in _rows(await _client.get('/commerce/stock/movements',
            query: <String, String?>{'productId': productId, 'limit': '$limit', if (offset > 0) 'offset': '$offset'})))
          stockMovementFromJson(r),
      ];

  Future<void> addMovement(StockChange c) => _client.post('/commerce/stock/movements', body: <String, dynamic>{
        'productId': c.productId,
        'qtyChange': c.change,
        'reason': c.reason.wire,
        if (c.note != null) 'note': c.note,
      });

  Future<List<StockBatch>> getBatches({required int withinDays}) async => <StockBatch>[
        for (final Map<String, dynamic> r
            in _rows(await _client.get('/products/batches', query: <String, String?>{'within': '$withinDays'})))
          stockBatchFromJson(r),
      ];

  Future<void> receiveBatches(List<ReceiveBatchItem> items) =>
      _client.post('/products/batches/receive', body: <String, dynamic>{
        'items': <Map<String, dynamic>>[
          for (final ReceiveBatchItem i in items)
            <String, dynamic>{
              'productId': i.productId,
              'qty': i.quantity,
              'expiry': _day(i.expires),
              if (i.number != null) 'batchNo': i.number,
              if (i.cost != null) 'cost': i.cost,
              if (i.note != null) 'note': i.note,
            },
        ],
      });

  /// Everything left in the batch leaves the stock.
  Future<void> writeOffBatch(String id) =>
      _client.post('/products/batches/$id/write-off', body: const <String, dynamic>{});

  /// Names by user id, for the managers. Others may not read the team.
  Future<Map<String, String>> getPeople() async => <String, String>{
        for (final Map<String, dynamic> r in _rows(await _client.get('/team')))
          if (r['fullName'] case final String name) r['userId'] as String: name,
      };
}
