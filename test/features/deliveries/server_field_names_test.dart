import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/deliveries/data/delivery_detail_remote_data_source.dart';
import 'package:raqimo/features/deliveries/domain/entities/new_delivery.dart';
import 'package:raqimo/features/tasks/data/task_comment_remote_data_source.dart';
import 'package:raqimo/features/tasks/domain/entities/task_comment.dart';
import 'package:raqimo/features/workspace/data/workspace_remote_data_source.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

class _Client extends BackendApiClient {
  _Client(this.answer) : super(businessIdProvider: _none);
  static String _none() => '';
  final dynamic answer;
  Object? sent;

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => answer;
  @override
  Future<dynamic> post(String path, {Object? body}) async {
    sent = body;
    return answer;
  }
}

void main() {
  test('a delivery reads when the courier was last seen and who set the pin', () async {
    final Delivery d = (await WorkspaceRemoteDataSource(_Client(<String, dynamic>{
      'data': <dynamic>[
        <String, dynamic>{
          'id': 'd',
          'status': 'in_transit',
          'last_seen_at': '2026-12-25T06:00:00Z',
          'dest_source': 'customer',
          'courier_name': 'Hany',
          'cash_collected': '150.50',
        },
      ],
    })).deliveries(mine: false, active: true))
        .single;
    expect(d.courierSeenAt, DateTime.utc(2026, 12, 25, 6).toLocal());
    expect(d.customerPinned, isTrue);
    expect((d.courierName, d.cashCollected), ('Hany', 150.5));
  });

  test('the cash at the door goes with a delivered order only', () async {
    final _Client client = _Client(<String, dynamic>{'id': 'd', 'status': 'delivered'});
    final WorkspaceRemoteDataSource source = WorkspaceRemoteDataSource(client);
    await source.progress('d', 'delivered', null, null, cash: 150.5);
    expect(client.sent, <String, dynamic>{'status': 'delivered', 'cashCollected': 150.5});
    await source.progress('d', 'failed', 'No answer', null, cash: 150.5);
    expect(client.sent, <String, dynamic>{'status': 'failed', 'failureReason': 'No answer'});
  });

  test('a comment reads its author and time from the server columns', () async {
    final TaskComment c = (await TaskCommentRemoteDataSource(_Client(<dynamic>[
      <String, dynamic>{'id': 'c', 'body': 'Hi', 'author_user_id': 'u1', 'created_at': '2026-12-24T10:00:00Z'},
    ])).comments('t'))
        .single;
    expect(c.authorId, 'u1');
    expect(c.createdAt, DateTime.utc(2026, 12, 24, 10).toLocal());
  });

  test('a new delivery leaves empty fields to the server', () async {
    final _Client client = _Client(<String, dynamic>{'id': 'd', 'status': 'pending'});
    await DeliveryDetailRemoteDataSource(client)
        .create(const NewDelivery(orderId: 'o', address: ' 5 Nile St ', destination: GeoPoint(30, 31)));
    expect(client.sent, <String, dynamic>{'orderId': 'o', 'address': '5 Nile St', 'destLat': 30.0, 'destLng': 31.0});
  });
}
