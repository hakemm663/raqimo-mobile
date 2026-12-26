import '../../workspace/domain/entities/workspace_entities.dart';

/// A courier's open stops in the order they are worked: the one being driven
/// to, then what is already in the car, then what still has to be picked up.
/// The backend sorts by last change, which is not a route.
List<Delivery> courierRoute(List<Delivery> deliveries) {
  int rank(Delivery d) => switch (d.status) {
        'in_transit' => 0,
        'picked_up' => 1,
        _ => 2,
      };
  return <Delivery>[
    for (int r = 0; r <= 2; r++)
      ...deliveries.where((Delivery d) => d.isOpen && rank(d) == r),
  ];
}
