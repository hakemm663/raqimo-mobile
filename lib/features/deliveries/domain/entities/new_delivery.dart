import '../../../workspace/domain/entities/workspace_entities.dart';

/// What the dispatcher fills in. With an [orderId] the server completes the
/// empty details from the order's customer.
class NewDelivery {
  const NewDelivery({
    this.orderId,
    this.courierUserId,
    this.recipientName = '',
    this.recipientPhone = '',
    this.address = '',
    this.city = '',
    this.destination,
  });
  final String? orderId;
  final String? courierUserId;
  final String recipientName;
  final String recipientPhone;
  final String address;
  final String city;
  final GeoPoint? destination;

  /// A courier needs somewhere to go: an order, or an address.
  bool get isComplete => orderId != null || address.trim().isNotEmpty;
}

/// People who may carry a delivery.
List<TeamMember> couriersIn(List<TeamMember> team) => <TeamMember>[
      for (final TeamMember m in team)
        if (const <WorkRole>{WorkRole.courier, WorkRole.staff, WorkRole.admin, WorkRole.owner}.contains(m.role)) m,
    ];
