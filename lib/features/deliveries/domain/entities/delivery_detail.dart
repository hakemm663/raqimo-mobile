// Delivery detail entity — richer than the workspace Delivery.
// (pure Dart — no Flutter imports)
// GET /deliveries/{id} returns extra timeline fields.

export '../../../../features/workspace/domain/entities/workspace_entities.dart'
    show Delivery, GeoPoint;

class DeliveryDetail {
  const DeliveryDetail({
    required this.id,
    required this.status,
    this.recipientName,
    this.recipientPhone,
    this.address,
    this.city,
    this.destLat,
    this.destLng,
    this.orderNumber,
    this.failureReason,
    this.proofNote,
    this.trackingUrl,
    this.courierId,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.cashCollected,
  });
  final String id;
  final String status;
  final String? recipientName;
  final String? recipientPhone;
  final String? address;
  final String? city;
  final double? destLat;
  final double? destLng;
  final String? orderNumber;
  final String? failureReason;
  final String? proofNote;
  final String? trackingUrl;
  final String? courierId;
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final num? cashCollected; // null when no cash-on-delivery

  bool get onTheWay => status == 'picked_up' || status == 'in_transit';
  bool get isOpen =>
      !(status == 'delivered' || status == 'cancelled' || status == 'failed');
}

/// All statuses accepted by DeliveryProgressDto (openapi.json verified).
enum DeliveryProgressStatus {
  pickedUp('picked_up'),
  inTransit('in_transit'),
  delivered('delivered'),
  failed('failed');

  const DeliveryProgressStatus(this.apiValue);
  final String apiValue;
}
