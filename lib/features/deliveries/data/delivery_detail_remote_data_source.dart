import '../../../core/api/backend_api_client.dart';
import '../domain/entities/delivery_detail.dart';
import '../domain/entities/new_delivery.dart';

/// REST calls for delivery detail, assign, and progress endpoints.
/// Paths verified against openapi.json:
///   GET  /deliveries/{id}           — full detail
///   POST /deliveries/{id}/assign    — AssignCourierDto { courierUserId }
///   POST /deliveries/{id}/progress  — DeliveryProgressDto { status, proofNote?, failureReason?, lat?, lng? }
class DeliveryDetailRemoteDataSource {
  const DeliveryDetailRemoteDataSource(this._c);
  final BackendApiClient _c;

  static DateTime? _date(dynamic v) =>
      v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;
  static double? _dbl(dynamic v) =>
      v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

  DeliveryDetail _detail(Map<String, dynamic> d) => DeliveryDetail(
        id: d['id'] as String,
        status: d['status'] as String? ?? 'pending',
        recipientName: d['recipient_name'] as String?,
        recipientPhone: d['recipient_phone'] as String?,
        address: d['address'] as String?,
        city: d['city'] as String?,
        destLat: _dbl(d['dest_lat']),
        destLng: _dbl(d['dest_lng']),
        orderNumber:
            (d['order'] as Map<String, dynamic>?)?['order_number'] as String?,
        failureReason: d['failure_reason'] as String?,
        proofNote: d['proof_note'] as String?,
        trackingUrl: d['tracking_url'] as String?,
        courierId: d['courier_user_id'] as String?,
        assignedAt: _date(d['assigned_at']),
        pickedUpAt: _date(d['picked_up_at']),
        deliveredAt: _date(d['delivered_at']),
        cashCollected: d['cash_collected'] as num?,
      );

  /// POST /deliveries — CreateDeliveryDto. Empty fields are left out, so the
  /// server can fill them from the order's customer.
  Future<DeliveryDetail> create(NewDelivery n) async =>
      _detail(await _c.post('/deliveries', body: <String, dynamic>{
        if (n.orderId != null) 'orderId': n.orderId,
        if (n.courierUserId != null) 'courierUserId': n.courierUserId,
        for (final (String key, String value) in <(String, String)>[
          ('recipientName', n.recipientName),
          ('recipientPhone', n.recipientPhone),
          ('address', n.address),
          ('city', n.city),
        ])
          if (value.trim().isNotEmpty) key: value.trim(),
        if (n.destination case final GeoPoint at) ...<String, dynamic>{'destLat': at.lat, 'destLng': at.lng},
      }) as Map<String, dynamic>);

  /// GET /deliveries/{id}
  Future<DeliveryDetail> detail(String id) async =>
      _detail(await _c.get('/deliveries/$id') as Map<String, dynamic>);

  /// POST /deliveries/{id}/assign
  Future<DeliveryDetail> assign(String id, String? courierUserId) async =>
      _detail(await _c.post('/deliveries/$id/assign',
          body: <String, dynamic>{'courierUserId': courierUserId}) as Map<String, dynamic>);

  /// POST /deliveries/{id}/progress
  Future<DeliveryDetail> progress(
    String id,
    DeliveryProgressStatus status, {
    String? proofNote,
    String? failureReason,
    GeoPoint? at,
  }) async =>
      _detail(await _c.post('/deliveries/$id/progress', body: <String, dynamic>{
        'status': status.apiValue,
        if (proofNote != null && proofNote.isNotEmpty) 'proofNote': proofNote,
        if (failureReason != null && failureReason.isNotEmpty) 'failureReason': failureReason,
        if (at != null) 'lat': at.lat,
        if (at != null) 'lng': at.lng,
      }) as Map<String, dynamic>);
}
