import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/pos/data/datasources/pos_remote_data_source.dart';
import 'package:raqimo/features/pos/domain/entities/cashier_review.dart';

class _Api extends Fake implements BackendApiClient {
  _Api({this.shiftsFail});
  final BackendApiException? shiftsFail;
  final Map<String, Map<String, String?>?> asked = <String, Map<String, String?>?>{};

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    asked[path] = query;
    if (shiftsFail case final BackendApiException e) throw e;
    // As pos_shift_list answers.
    return <dynamic>[
      <String, dynamic>{'id': 's1', 'openedAt': '2026-12-30T08:00:00Z', 'openingCash': 500, 'cashier': 'Mona'},
      <String, dynamic>{
        'id': 's2',
        'openedAt': '2026-12-29T08:00:00Z',
        'closedAt': '2026-12-29T16:00:00Z',
        'openingCash': 500,
        'expectedCash': 900,
        'countedCash': 880,
        'difference': -20,
      },
    ];
  }

  @override
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 2000}) async {
    asked[path] = query;
    return path.endsWith('/returns')
        ? <dynamic>[
            <String, dynamic>{
              'order_id': 'o1',
              'return_number': 'RET-1',
              'kind': 'refund',
              'total': '57.00',
              'created_at': '2026-12-30T09:00:00Z',
              'recorded_by_name': 'Mona',
            }
          ]
        : <dynamic>[];
  }
}

void main() {
  final DateTime from = DateTime(2026, 12, 29);

  test('the review reads the real drawers and returns', () async {
    final _Api api = _Api();
    final CashierReview r = await PosRemoteDataSourceImpl(api).getReview(from);
    expect(api.asked['/commerce/pos/shifts'], <String, String?>{'from': '2026-12-29'});
    expect(
        r.shifts.map((s) => (s.cashier, s.isOpen, s.difference)), <Object>[('Mona', true, null), (null, false, -20)]);
    expect((r.returns.single.number, r.returns.single.total, r.returns.single.by), ('RET-1', 57, 'Mona'));
  });

  test('a business without a till has none, any other error is told', () async {
    final CashierReview r = await PosRemoteDataSourceImpl(
            _Api(shiftsFail: const BackendApiException(403, 'x', code: 'module_not_for_type')))
        .getReview(from);
    expect(r.shifts, isEmpty);
    expect(PosRemoteDataSourceImpl(_Api(shiftsFail: const BackendApiException(500, 'x'))).getReview(from),
        throwsA(isA<BackendApiException>()));
  });
}
