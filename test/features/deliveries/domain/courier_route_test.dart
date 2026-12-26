import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/deliveries/domain/courier_route.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

void main() {
  List<String> ids(List<Delivery> l) =>
      l.map((Delivery d) => d.id).toList();

  test('the stop being driven to comes first, whatever changed last', () {
    expect(
        ids(courierRoute(const <Delivery>[
          Delivery(id: 'new', status: 'assigned'),
          Delivery(id: 'inCar', status: 'picked_up'),
          Delivery(id: 'driving', status: 'in_transit'),
        ])),
        <String>['driving', 'inCar', 'new']);
  });

  test('finished deliveries are not stops', () {
    expect(
        ids(courierRoute(const <Delivery>[
          Delivery(id: 'a', status: 'delivered'),
          Delivery(id: 'b', status: 'failed'),
          Delivery(id: 'c', status: 'assigned'),
        ])),
        <String>['c']);
  });
}
